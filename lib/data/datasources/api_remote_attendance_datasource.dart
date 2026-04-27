import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/services/storage_service.dart';
import '../models/attendance_record.dart';
import '../models/sync_error.dart';
import 'remote_attendance_datasource.dart';

class ApiRemoteAttendanceDataSource implements RemoteAttendanceDataSource {
  ApiRemoteAttendanceDataSource(this._storageService, this._client);

  final StorageService _storageService;
  final http.Client _client;

  String get _baseUrl {
    final raw = (_storageService.settingsBox.get('syncBaseUrl') as String?)?.trim();
    if (raw == null || raw.isEmpty) {
      return 'http://localhost:8080';
    }
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  String? get _token {
    final raw = (_storageService.settingsBox.get('syncApiToken') as String?)?.trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = _token;
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  @override
  Future<AttendanceRecord?> getById(String id) async {
    http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse('$_baseUrl/attendance/$id'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const SyncException(
        type: SyncErrorType.timeout,
        message: 'Request timed out while fetching remote record.',
      );
    } on SocketException {
      throw const SyncException(
        type: SyncErrorType.network,
        message: 'Network unavailable while fetching remote record.',
      );
    }

    if (response.statusCode == 404) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SyncException(
        type: _mapStatusToType(response.statusCode),
        message: 'Failed to fetch remote record ($id).',
        statusCode: response.statusCode,
      );
    }

    final body = _decode(response.body);
    if (body is! Map) {
      throw const SyncException(
        type: SyncErrorType.parsing,
        message: 'Invalid response format for remote record.',
      );
    }

    return AttendanceRecord.fromMap(body);
  }

  @override
  Future<void> upsertRecord(AttendanceRecord record) async {
    http.Response response;
    try {
      response = await _client
          .put(
            Uri.parse('$_baseUrl/attendance/${record.id}'),
            headers: _headers,
            body: jsonEncode(record.toMap()),
          )
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const SyncException(
        type: SyncErrorType.timeout,
        message: 'Request timed out while syncing record.',
      );
    } on SocketException {
      throw const SyncException(
        type: SyncErrorType.network,
        message: 'Network unavailable while syncing record.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SyncException(
        type: _mapStatusToType(response.statusCode),
        message: 'Failed to upsert remote record.',
        statusCode: response.statusCode,
      );
    }
  }

  dynamic _decode(String raw) {
    try {
      return jsonDecode(raw);
    } on FormatException {
      throw const SyncException(
        type: SyncErrorType.parsing,
        message: 'Invalid JSON response from sync API.',
      );
    }
  }

  SyncErrorType _mapStatusToType(int statusCode) {
    if (statusCode == 401 || statusCode == 403) {
      return SyncErrorType.unauthorized;
    }
    if (statusCode >= 500) return SyncErrorType.server;
    if (statusCode >= 400) return SyncErrorType.validation;
    return SyncErrorType.unknown;
  }
}
