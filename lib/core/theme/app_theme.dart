import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Atelier theme — a light-first, warm and soft Material 3 setup with a
/// refined dark counterpart. Everything funnels through these themes so
/// screens stay free of one-off colors.
///
/// The primary call-to-action ("ink") inverts per theme: deep charcoal pills
/// on the porcelain light canvas, warm-white pills in the dark theme.
class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme => _build(
        brightness: Brightness.light,
        bg: AppColors.bgLight,
        surface: AppColors.surfaceLight,
        surfaceHi: AppColors.surfaceHiLight,
        stroke: AppColors.strokeLight,
        textPrimary: AppColors.textPrimaryLight,
        textMuted: AppColors.textMutedLight,
        ctaBg: AppColors.ink,
        ctaFg: Colors.white,
        systemOverlay: SystemUiOverlayStyle.dark,
      );

  static ThemeData get darkTheme => _build(
        brightness: Brightness.dark,
        bg: AppColors.bg,
        surface: AppColors.surface,
        surfaceHi: AppColors.surfaceHi,
        stroke: AppColors.stroke,
        textPrimary: AppColors.textPrimary,
        textMuted: AppColors.textMuted,
        ctaBg: AppColors.textPrimary,
        ctaFg: AppColors.ink,
        systemOverlay: SystemUiOverlayStyle.light,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color bg,
    required Color surface,
    required Color surfaceHi,
    required Color stroke,
    required Color textPrimary,
    required Color textMuted,
    required Color ctaBg,
    required Color ctaFg,
    required SystemUiOverlayStyle systemOverlay,
  }) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryPale,
      onPrimaryContainer: const Color(0xFF4C1D95),
      secondary: AppColors.accent,
      onSecondary: const Color(0xFF042F2A),
      secondaryContainer: AppColors.accentPale,
      onSecondaryContainer: const Color(0xFF0F5049),
      tertiary: ctaBg,
      onTertiary: ctaFg,
      error: AppColors.danger,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textMuted,
      outline: stroke,
      outlineVariant: stroke,
      shadow: const Color(0x33140E2E),
    );

    final textTheme = AppTypography.textTheme(textPrimary, textMuted);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.rLg,
          side: isLight ? BorderSide.none : BorderSide(color: stroke),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: systemOverlay,
        titleTextStyle: textTheme.headlineSmall,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceHi,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 26,
            color: states.contains(WidgetState.selected)
                ? ctaBg
                : textMuted.withValues(alpha: 0.75),
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelMedium!.copyWith(
            fontSize: 11.5,
            color: states.contains(WidgetState.selected)
                ? textPrimary
                : textMuted.withValues(alpha: 0.85),
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ctaBg,
          foregroundColor: ctaFg,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.rPill),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          backgroundColor: surface,
          minimumSize: const Size(0, 54),
          side: BorderSide(color: stroke),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.rPill),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ctaBg,
        foregroundColor: ctaFg,
        elevation: isLight ? 4 : 2,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rPill),
        extendedTextStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceHi,
        hintStyle: TextStyle(color: textMuted),
        labelStyle: TextStyle(color: textMuted),
        prefixIconColor: textMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.rMd,
          borderSide: isLight ? BorderSide.none : BorderSide(color: stroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.rMd,
          borderSide: isLight ? BorderSide.none : BorderSide(color: stroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.rMd,
          borderSide: BorderSide(color: ctaBg, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceHi,
        selectedColor: AppColors.primaryPale,
        disabledColor: surfaceHi,
        side: BorderSide(color: isLight ? Colors.transparent : stroke),
        labelStyle: textTheme.labelMedium!.copyWith(color: textPrimary),
        secondaryLabelStyle: textTheme.labelMedium!,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rPill),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      dividerTheme: DividerThemeData(
        color: isLight ? const Color(0x0F17141F) : stroke,
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.white : textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : (isLight ? const Color(0xFFDFDBE8) : surfaceHi),
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: isLight ? const Color(0xFFE3DFEC) : stroke,
        thumbColor: isLight ? Colors.white : AppColors.primarySoft,
        overlayColor: AppColors.primary.withValues(alpha: 0.12),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ctaBg,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: ctaFg),
        actionTextColor: AppColors.primarySoft,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceHi,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rXl),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceHi,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textMuted,
        textColor: textPrimary,
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodySmall,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? ctaBg : surfaceHi,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? ctaFg : textMuted,
          ),
          textStyle: WidgetStateProperty.all(
            textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          side: WidgetStateProperty.all(
            BorderSide(color: isLight ? Colors.transparent : stroke),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: AppRadius.rPill),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surfaceHi,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
        textStyle: textTheme.bodyMedium,
      ),
      iconTheme: IconThemeData(color: textPrimary),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }
}
