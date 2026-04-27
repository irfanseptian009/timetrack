enum SyncErrorType {
  network,
  timeout,
  unauthorized,
  server,
  validation,
  parsing,
  unknown,
}

class SyncException implements Exception {
  const SyncException({
    required this.type,
    required this.message,
    this.statusCode,
  });

  final SyncErrorType type;
  final String message;
  final int? statusCode;

  @override
  String toString() {
    final code = statusCode == null ? '' : ' (HTTP $statusCode)';
    return '$type$code: $message';
  }
}

class SyncFailure {
  const SyncFailure({
    required this.recordId,
    required this.type,
    required this.message,
    this.statusCode,
  });

  final String recordId;
  final SyncErrorType type;
  final String message;
  final int? statusCode;

  Map<String, dynamic> toMap() {
    return {
      'recordId': recordId,
      'type': type.name,
      'message': message,
      'statusCode': statusCode,
    };
  }

  factory SyncFailure.fromMap(Map<dynamic, dynamic> map) {
    final typeName = map['type'] as String? ?? SyncErrorType.unknown.name;
    final type = SyncErrorType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => SyncErrorType.unknown,
    );

    return SyncFailure(
      recordId: map['recordId'] as String? ?? 'unknown',
      type: type,
      message: map['message'] as String? ?? 'Unknown sync failure.',
      statusCode: (map['statusCode'] as num?)?.toInt(),
    );
  }
}
