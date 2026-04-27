import '../models/attendance_record.dart';

abstract class RemoteAttendanceDataSource {
  Future<AttendanceRecord?> getById(String id);

  Future<void> upsertRecord(AttendanceRecord record);
}
