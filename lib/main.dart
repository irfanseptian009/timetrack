import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/i18n/app_locale.dart';
import 'core/providers/app_providers.dart';
import 'core/services/ad_service.dart';
import 'core/services/location_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'presentation/app_shell.dart';
import 'presentation/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  await storageService.initialize();

  await initializeDateFormatting('id');
  await initializeDateFormatting('en');

  final notificationService = NotificationService();
  await notificationService.initialize();
  await notificationService.requestPermissions();

  final adService = AdService();
  // Fire-and-forget: the UMP consent flow + Mobile Ads init happen in the
  // background so this offline-first app's core features are never gated
  // behind an ad-consent dialog. Ad surfaces simply stay empty until ready.
  unawaited(adService.initialize());

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
        locationServiceProvider.overrideWithValue(LocationService()),
        notificationServiceProvider.overrideWithValue(notificationService),
        adServiceProvider.overrideWithValue(adService),
      ],
      child: const TimeTrackApp(),
    ),
  );
}

class TimeTrackApp extends ConsumerWidget {
  const TimeTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);

    return MaterialApp(
      title: 'TimeTrack Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      locale: settings.language.locale,
      supportedLocales: AppLang.values.map((lang) => lang.locale).toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _RootRouter(),
    );
  }
}

/// Decides the first screen: onboarding (first run) → login → app shell.
class _RootRouter extends ConsumerWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboardingSeen = ref.watch(
      settingsControllerProvider.select((s) => s.onboardingSeen),
    );

    final Widget screen =
        onboardingSeen ? const AppShell() : const OnboardingScreen();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: KeyedSubtree(key: ValueKey(screen.runtimeType), child: screen),
    );
  }
}
