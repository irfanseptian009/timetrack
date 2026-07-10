import 'package:flutter/material.dart';

/// Typography scale for Nebula. Plus Jakarta Sans carries the UI; JetBrains
/// Mono is the technical voice for live numerals (timers, big metrics) —
/// the signature of the design.
class AppTypography {
  const AppTypography._();

  static const String fontFamily = 'PlusJakartaSans';
  static const String monoFamily = 'JetBrainsMono';

  /// Big technical numerals (timer, hero metrics).
  static TextStyle mono({
    double fontSize = 44,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double? letterSpacing,
    double? height,
  }) =>
      TextStyle(
        fontFamily: monoFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing ?? -1,
        height: height,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextTheme textTheme(Color primary, Color muted) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 46,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.6,
        color: primary,
        height: 1.0,
      ),
      displayMedium: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        color: primary,
        height: 1.05,
      ),
      headlineMedium: TextStyle(
        fontSize: 27,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: primary,
        height: 1.1,
      ),
      headlineSmall: TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: primary,
        height: 1.15,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: TextStyle(fontSize: 15.5, color: primary, height: 1.45),
      bodyMedium: TextStyle(fontSize: 14, color: primary, height: 1.45),
      bodySmall: TextStyle(fontSize: 12.5, color: muted, height: 1.4),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: primary,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: muted,
        letterSpacing: 0.2,
      ),
    );
  }
}
