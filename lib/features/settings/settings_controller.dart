import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_locale.dart';
import '../../core/providers/app_providers.dart';

class SettingsState {
  const SettingsState({
    required this.darkMode,
    required this.language,
    required this.attendanceEnabled,
    required this.dailyTargetHours,
    required this.remindersEnabled,
    required this.watermarkEnabled,
    required this.watermarkStyle,
    required this.watermarkLogoPath,
    required this.watermarkPosition,
    required this.watermarkOpacity,
    required this.watermarkSize,
    required this.officeName,
    required this.officeLat,
    required this.officeLng,
    required this.officeRadius,
    required this.onboardingSeen,
  });

  final bool darkMode;
  final AppLang language;

  /// Whether the personal attendance tracker (its own tab) is active.
  /// Chosen during onboarding; can be flipped anytime in Profile.
  final bool attendanceEnabled;
  final double dailyTargetHours;
  final bool remindersEnabled;
  final bool watermarkEnabled;
  final String watermarkStyle;
  final String? watermarkLogoPath;
  final String watermarkPosition;
  final double watermarkOpacity;
  final double watermarkSize;
  final String? officeName;
  final double? officeLat;
  final double? officeLng;
  final double officeRadius;
  final bool onboardingSeen;

  bool get hasOffice => officeLat != null && officeLng != null;

  SettingsState copyWith({
    bool? darkMode,
    AppLang? language,
    bool? attendanceEnabled,
    double? dailyTargetHours,
    bool? remindersEnabled,
    bool? watermarkEnabled,
    String? watermarkStyle,
    String? watermarkLogoPath,
    bool clearLogo = false,
    String? watermarkPosition,
    double? watermarkOpacity,
    double? watermarkSize,
    String? officeName,
    double? officeLat,
    double? officeLng,
    double? officeRadius,
    bool? onboardingSeen,
  }) {
    return SettingsState(
      darkMode: darkMode ?? this.darkMode,
      language: language ?? this.language,
      attendanceEnabled: attendanceEnabled ?? this.attendanceEnabled,
      dailyTargetHours: dailyTargetHours ?? this.dailyTargetHours,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      watermarkEnabled: watermarkEnabled ?? this.watermarkEnabled,
      watermarkStyle: watermarkStyle ?? this.watermarkStyle,
      watermarkLogoPath: clearLogo ? null : (watermarkLogoPath ?? this.watermarkLogoPath),
      watermarkPosition: watermarkPosition ?? this.watermarkPosition,
      watermarkOpacity: watermarkOpacity ?? this.watermarkOpacity,
      watermarkSize: watermarkSize ?? this.watermarkSize,
      officeName: officeName ?? this.officeName,
      officeLat: officeLat ?? this.officeLat,
      officeLng: officeLng ?? this.officeLng,
      officeRadius: officeRadius ?? this.officeRadius,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    );
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController(this.ref)
      : super(
          const SettingsState(
            darkMode: true,
            language: AppLang.id,
            attendanceEnabled: false,
            dailyTargetHours: 8,
            remindersEnabled: false,
            watermarkEnabled: true,
            watermarkStyle: 'classic',
            watermarkLogoPath: null,
            watermarkPosition: 'bottomLeft',
            watermarkOpacity: 0.6,
            watermarkSize: 1.0,
            officeName: null,
            officeLat: null,
            officeLng: null,
            officeRadius: 150,
            onboardingSeen: false,
          ),
        ) {
    _restore();
  }

  final Ref ref;

  void _restore() {
    final box = ref.read(storageServiceProvider).settingsBox;
    state = SettingsState(
      darkMode: box.get('darkMode', defaultValue: true) as bool,
      language: AppLang.fromCode(box.get('language') as String?),
      attendanceEnabled:
          box.get('attendanceEnabled', defaultValue: false) as bool,
      dailyTargetHours:
          (box.get('dailyTargetHours', defaultValue: 8) as num).toDouble(),
      remindersEnabled: box.get('remindersEnabled', defaultValue: false) as bool,
      watermarkEnabled: box.get('watermarkEnabled', defaultValue: true) as bool,
      watermarkStyle: box.get('watermarkStyle', defaultValue: 'classic') as String,
      watermarkLogoPath: box.get('watermarkLogoPath') as String?,
      watermarkPosition:
          box.get('watermarkPosition', defaultValue: 'bottomLeft') as String,
      watermarkOpacity:
          (box.get('watermarkOpacity', defaultValue: 0.6) as num).toDouble(),
      watermarkSize:
          (box.get('watermarkSize', defaultValue: 1.0) as num).toDouble(),
      officeName: box.get('officeName') as String?,
      officeLat: (box.get('officeLat') as num?)?.toDouble(),
      officeLng: (box.get('officeLng') as num?)?.toDouble(),
      officeRadius: (box.get('officeRadius', defaultValue: 150) as num).toDouble(),
      onboardingSeen: box.get('onboardingSeen', defaultValue: false) as bool,
    );
  }

  Future<void> _put(String key, dynamic value) async {
    await ref.read(storageServiceProvider).settingsBox.put(key, value);
  }

  Future<void> toggleDarkMode(bool enabled) async {
    await _put('darkMode', enabled);
    state = state.copyWith(darkMode: enabled);
  }

  Future<void> setLanguage(AppLang lang) async {
    await _put('language', lang.name);
    state = state.copyWith(language: lang);
  }

  Future<void> setAttendanceEnabled(bool enabled) async {
    await _put('attendanceEnabled', enabled);
    state = state.copyWith(attendanceEnabled: enabled);
  }

  Future<void> setDailyTarget(double hours) async {
    final clamped = hours.clamp(1, 16).toDouble();
    await _put('dailyTargetHours', clamped);
    state = state.copyWith(dailyTargetHours: clamped);
  }

  Future<void> toggleReminders(bool enabled) async {
    await _put('remindersEnabled', enabled);
    state = state.copyWith(remindersEnabled: enabled);
    await ref.read(notificationServiceProvider).setDefaultReminders(enabled: enabled);
  }

  Future<void> toggleWatermark(bool enabled) async {
    await _put('watermarkEnabled', enabled);
    state = state.copyWith(watermarkEnabled: enabled);
  }

  Future<void> updateWatermarkStyle(String style) async {
    await _put('watermarkStyle', style);
    state = state.copyWith(watermarkStyle: style);
  }

  Future<void> updateWatermarkLogoPath(String? path) async {
    final box = ref.read(storageServiceProvider).settingsBox;
    if (path == null || path.isEmpty) {
      await box.delete('watermarkLogoPath');
      state = state.copyWith(clearLogo: true);
      return;
    }
    await box.put('watermarkLogoPath', path);
    state = state.copyWith(watermarkLogoPath: path);
  }

  Future<void> updateWatermarkPosition(String position) async {
    await _put('watermarkPosition', position);
    state = state.copyWith(watermarkPosition: position);
  }

  Future<void> updateWatermarkOpacity(double value) async {
    final clamped = value.clamp(0.2, 1.0);
    await _put('watermarkOpacity', clamped);
    state = state.copyWith(watermarkOpacity: clamped);
  }

  Future<void> updateWatermarkSize(double value) async {
    final clamped = value.clamp(0.6, 1.6);
    await _put('watermarkSize', clamped);
    state = state.copyWith(watermarkSize: clamped);
  }

  Future<void> setOffice({
    required String name,
    required double lat,
    required double lng,
  }) async {
    await _put('officeName', name);
    await _put('officeLat', lat);
    await _put('officeLng', lng);
    state = state.copyWith(officeName: name, officeLat: lat, officeLng: lng);
  }

  Future<void> setOfficeRadius(double meters) async {
    final clamped = meters.clamp(50, 1000).toDouble();
    await _put('officeRadius', clamped);
    state = state.copyWith(officeRadius: clamped);
  }

  Future<void> markOnboardingSeen() async {
    await _put('onboardingSeen', true);
    state = state.copyWith(onboardingSeen: true);
  }
}
