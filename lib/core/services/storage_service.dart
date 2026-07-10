import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String attendanceBoxName = 'attendance_records';
  static const String settingsBoxName = 'settings';
  static const String authBoxName = 'auth';
  static const String remoteAttendanceBoxName = 'remote_attendance_mock';
  static const String syncMetaBoxName = 'sync_meta';
  static const String workPhotosBoxName = 'work_photos';
  static const String profileBoxName = 'profile';

  late final Box<dynamic> attendanceBox;
  late final Box<dynamic> settingsBox;
  late final Box<dynamic> authBox;
  late final Box<dynamic> remoteAttendanceBox;
  late final Box<dynamic> syncMetaBox;
  late final Box<dynamic> workPhotosBox;
  late final Box<dynamic> profileBox;

  Future<void> initialize() async {
    await Hive.initFlutter();
    attendanceBox = await Hive.openBox<dynamic>(attendanceBoxName);
    settingsBox = await Hive.openBox<dynamic>(settingsBoxName);
    authBox = await Hive.openBox<dynamic>(authBoxName);
    remoteAttendanceBox = await Hive.openBox<dynamic>(remoteAttendanceBoxName);
    syncMetaBox = await Hive.openBox<dynamic>(syncMetaBoxName);
    workPhotosBox = await Hive.openBox<dynamic>(workPhotosBoxName);
    profileBox = await Hive.openBox<dynamic>(profileBoxName);
  }
}
