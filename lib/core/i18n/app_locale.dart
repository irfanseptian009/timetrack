import 'dart:ui';

/// Supported UI languages. Selection is persisted in settings and drives both
/// [AppStrings] and Material localization.
enum AppLang {
  id,
  en;

  static AppLang fromCode(String? code) {
    return AppLang.values.firstWhere(
      (lang) => lang.name == code,
      orElse: () => AppLang.id,
    );
  }

  Locale get locale => Locale(name);

  String get label => switch (this) {
        AppLang.id => 'Bahasa Indonesia',
        AppLang.en => 'English',
      };

  String get shortLabel => switch (this) {
        AppLang.id => 'ID',
        AppLang.en => 'EN',
      };

  String get intlCode => name; // 'id' / 'en' for DateFormat
}
