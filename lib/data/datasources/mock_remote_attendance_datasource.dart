import '../../core/services/storage_service.dart';
import '../models/attendance_record.dart';
import 'remote_attendance_datasource.dart';

class MockRemoteAttendanceDataSource implements RemoteAttendanceDataSource {
  MockRemoteAttendanceDataSource(this._storageService);

  final StorageService _storageService;

  @override
  Future<AttendanceRecord?> getById(String id) async {
    final value = _storageService.remoteAttendanceBox.get(id);
    if (value is! Map) return null;
    return AttendanceRecord.fromMap(value);
  }

  @override
  Future<void> upsertRecord(AttendanceRecord record) async {
    await _storageService.remoteAttendanceBox.put(record.id, record.toMap());
  }
}
