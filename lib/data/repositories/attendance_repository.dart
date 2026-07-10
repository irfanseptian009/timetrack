import '../datasources/local_attendance_datasource.dart';
import '../datasources/remote_attendance_datasource.dart';
import '../models/attendance_record.dart';
import '../models/sync_error.dart';
import '../models/sync_result.dart';

class AttendanceRepository {
  AttendanceRepository(this._local, this._remote);

  final LocalAttendanceDataSource _local;
  final RemoteAttendanceDataSource _remote;

  Future<void> saveRecord(AttendanceRecord record) => _local.saveRecord(record);

  Future<void> deleteRecord(String id) => _local.deleteRecord(id);

  List<AttendanceRecord> getAllRecords() => _local.getAllRecords();

  AttendanceRecord? getActiveRecord() => _local.getActiveRecord();

  Future<SyncResult> syncPendingRecords() async {
    final pending = _local.getUnsyncedRecords();
    var syncedCount = 0;
    var conflictCount = 0;
    final failures = <SyncFailure>[];

    for (final local in pending) {
      try {
        final remote = await _retry(() => _remote.getById(local.id));
        final resolved = _resolve(local: local, remote: remote);

        if (_isConflict(local: local, remote: remote)) {
          conflictCount += 1;
        }

        final syncedRecord = resolved.copyWith(synced: true);
        await _retry(() => _remote.upsertRecord(syncedRecord));
        await _local.saveRecord(syncedRecord);
        syncedCount += 1;
      } catch (error) {
        failures.add(_toFailure(recordId: local.id, error: error));
      }
    }

    return SyncResult(
      syncedCount: syncedCount,
      conflictCount: conflictCount,
      failedCount: failures.length,
      totalPending: pending.length,
      completedAtUtc: DateTime.now().toUtc(),
      failures: failures,
    );
  }

  bool _isConflict({
    required AttendanceRecord local,
    required AttendanceRecord? remote,
  }) {
    if (remote == null) return false;
    return remote.checkOutUtc != null &&
        local.checkOutUtc != null &&
        remote.checkOutUtc != local.checkOutUtc;
  }

  AttendanceRecord _resolve({
    required AttendanceRecord local,
    required AttendanceRecord? remote,
  }) {
    if (remote == null) return local;
    if (local.checkOutUtc == null && remote.checkOutUtc != null) return remote;
    if (local.checkOutUtc != null && remote.checkOutUtc == null) return local;
    if (local.checkOutUtc == null && remote.checkOutUtc == null) return local;

    final localOut = local.checkOutUtc!;
    final remoteOut = remote.checkOutUtc!;
    return localOut.isAfter(remoteOut) ? local : remote;
  }

  Future<T> _retry<T>(Future<T> Function() action) async {
    const delays = [
      Duration(milliseconds: 200),
      Duration(milliseconds: 500),
      Duration(milliseconds: 1000),
    ];

    Object? lastError;
    for (var i = 0; i <= delays.length; i++) {
      try {
        return await action();
      } catch (error) {
        lastError = error;
        if (i == delays.length) break;
        await Future<void>.delayed(delays[i]);
      }
    }

    if (lastError is SyncException) {
      throw lastError;
    }
    throw SyncException(
      type: SyncErrorType.unknown,
      message: 'Sync retry failed: $lastError',
    );
  }

  SyncFailure _toFailure({required String recordId, required Object error}) {
    if (error is SyncException) {
      return SyncFailure(
        recordId: recordId,
        type: error.type,
        message: error.message,
        statusCode: error.statusCode,
      );
    }

    return SyncFailure(
      recordId: recordId,
      type: SyncErrorType.unknown,
      message: error.toString(),
    );
  }
}
