import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/local_attendance_datasource.dart';
import '../../data/datasources/local_work_photo_datasource.dart';
import '../../data/datasources/mock_remote_attendance_datasource.dart';
import '../../data/datasources/remote_attendance_datasource.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../data/repositories/work_photo_repository.dart';
import '../../features/attendance/attendance_controller.dart';
import '../../features/attendance/attendance_state.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/photos/photo_controller.dart';
import '../../features/photos/photo_state.dart';
import '../../features/profile/profile_controller.dart';
import '../../features/settings/settings_controller.dart';
import '../../features/sync/sync_controller.dart';
import '../../features/sync/sync_state.dart';
import '../i18n/app_strings.dart';
import '../services/ad_service.dart';
import '../services/backup_service.dart';
import '../services/export_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../services/sync_audit_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('StorageService override is required.');
});

final locationServiceProvider = Provider<LocationService>((ref) {
  throw UnimplementedError('LocationService override is required.');
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError('NotificationService override is required.');
});

final adServiceProvider = Provider<AdService>((ref) {
  throw UnimplementedError('AdService override is required.');
});

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService();
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(storageServiceProvider));
});

final syncAuditServiceProvider = Provider<SyncAuditService>((ref) {
  return SyncAuditService(ref.watch(storageServiceProvider));
});

final localAttendanceDataSourceProvider = Provider<LocalAttendanceDataSource>((
  ref,
) {
  return LocalAttendanceDataSource(ref.watch(storageServiceProvider));
});

final localWorkPhotoDataSourceProvider = Provider<LocalWorkPhotoDataSource>((
  ref,
) {
  return LocalWorkPhotoDataSource(ref.watch(storageServiceProvider));
});

final workPhotoRepositoryProvider = Provider<WorkPhotoRepository>((ref) {
  return WorkPhotoRepository(ref.watch(localWorkPhotoDataSourceProvider));
});

final mockRemoteAttendanceDataSourceProvider =
    Provider<MockRemoteAttendanceDataSource>((ref) {
      return MockRemoteAttendanceDataSource(ref.watch(storageServiceProvider));
    });

final remoteAttendanceDataSourceProvider = Provider<RemoteAttendanceDataSource>((
  ref,
) {
  return ref.watch(mockRemoteAttendanceDataSourceProvider);
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(
    ref.watch(localAttendanceDataSourceProvider),
    ref.watch(remoteAttendanceDataSourceProvider),
  );
});

final attendanceControllerProvider =
    StateNotifierProvider<AttendanceController, AttendanceState>((ref) {
      return AttendanceController(ref);
    });

final photoControllerProvider =
    StateNotifierProvider<PhotoController, PhotoState>((ref) {
      return PhotoController(ref);
    });

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((
  ref,
) {
  return AuthController(ref);
});

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, SettingsState>((ref) {
      return SettingsController(ref);
    });

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>((ref) {
      return ProfileController(ref);
    });

/// Localized strings derived from the current language setting.
final stringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(
    settingsControllerProvider.select((settings) => settings.language),
  );
  return AppStrings(lang);
});

final syncControllerProvider = StateNotifierProvider<SyncController, SyncState>((
  ref,
) {
  return SyncController(ref, ref.watch(syncAuditServiceProvider));
});
