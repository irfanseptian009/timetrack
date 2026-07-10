import '../../core/services/storage_service.dart';
import '../models/attendance_record.dart';

class LocalAttendanceDataSource {
  LocalAttendanceDataSource(this._storageService);

  final StorageService _storageService;

  Future<void> saveRecord(AttendanceRecord record) async {
    await _storageService.attendanceBox.put(record.id, record.toMap());
  }

  Future<void> deleteRecord(String id) async {
    await _storageService.attendanceBox.delete(id);
  }

  AttendanceRecord? getById(String id) {
    final value = _storageService.attendanceBox.get(id);
    if (value is! Map) return null;
    return AttendanceRecord.fromMap(value);
  }

  List<AttendanceRecord> getAllRecords() {
    final records = _storageService.attendanceBox.values
        .whereType<Map>()
        .map(AttendanceRecord.fromMap)
        .toList();

    records.sort((a, b) => b.checkInUtc.compareTo(a.checkInUtc));
    return records;
  }

  List<AttendanceRecord> getUnsyncedRecords() {
    return getAllRecords().where((record) => !record.synced).toList();
  }

  AttendanceRecord? getActiveRecord() {
    for (final value in _storageService.attendanceBox.values) {
      if (value is! Map) continue;
      final record = AttendanceRecord.fromMap(value);
      if (record.isActive) return record;
    }
    return null;
  }
}
