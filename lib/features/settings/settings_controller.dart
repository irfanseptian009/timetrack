import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';

class SettingsState {
  const SettingsState({
    required this.darkMode,
    required this.remindersEnabled,
    required this.watermarkEnabled,
    required this.watermarkStyle,
  });

  final bool darkMode;
  final bool remindersEnabled;
  final bool watermarkEnabled;
  final String watermarkStyle;

  SettingsState copyWith({
    bool? darkMode,
    bool? remindersEnabled,
    bool? watermarkEnabled,
    String? watermarkStyle,
  }) {
    return SettingsState(
      darkMode: darkMode ?? this.darkMode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      watermarkEnabled: watermarkEnabled ?? this.watermarkEnabled,
      watermarkStyle: watermarkStyle ?? this.watermarkStyle,
    );
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController(this.ref)
    : super(
        const SettingsState(
          darkMode: false,
          remindersEnabled: false,
          watermarkEnabled: true,
          watermarkStyle: 'classic',
        ),
      ) {
    _restore();
  }

  final Ref ref;

  void _restore() {
    final box = ref.read(storageServiceProvider).settingsBox;
    state = SettingsState(
      darkMode: box.get('darkMode', defaultValue: false) as bool,
      remindersEnabled: box.get('remindersEnabled', defaultValue: false) as bool,
      watermarkEnabled: box.get('watermarkEnabled', defaultValue: true) as bool,
      watermarkStyle: box.get('watermarkStyle', defaultValue: 'classic') as String,
    );
  }

  Future<void> toggleDarkMode(bool enabled) async {
    final box = ref.read(storageServiceProvider).settingsBox;
    await box.put('darkMode', enabled);
    state = state.copyWith(darkMode: enabled);
  }

  Future<void> toggleReminders(bool enabled) async {
    final box = ref.read(storageServiceProvider).settingsBox;
    await box.put('remindersEnabled', enabled);
    state = state.copyWith(remindersEnabled: enabled);
    await ref.read(notificationServiceProvider).setDefaultReminders(enabled: enabled);
  }

  Future<void> toggleWatermark(bool enabled) async {
    final box = ref.read(storageServiceProvider).settingsBox;
    await box.put('watermarkEnabled', enabled);
    state = state.copyWith(watermarkEnabled: enabled);
  }

  Future<void> updateWatermarkStyle(String style) async {
    final box = ref.read(storageServiceProvider).settingsBox;
    await box.put('watermarkStyle', style);
    state = state.copyWith(watermarkStyle: style);
  }
}
