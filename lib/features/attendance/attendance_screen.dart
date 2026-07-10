import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/i18n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/attendance_record.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';
import '../history/history_screen.dart';
import 'session_detail_screen.dart';

/// The personal hours tracker — deliberately its own page, away from the
/// photo-first home. Live timer, check-in/out, break, target progress,
/// today's sessions, and a door to the full history.
class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  Future<void> _toggleAttendance(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(attendanceControllerProvider.notifier);
    final isWorking = ref.read(attendanceControllerProvider).activeRecord != null;
    final error = isWorking ? await controller.checkOut() : await controller.checkIn();
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (isWorking) {
      await ref.read(adServiceProvider).tryShowInterstitial(AdTrigger.checkout);
    }
  }

  Future<void> _toggleBreak(WidgetRef ref) async {
    final controller = ref.read(attendanceControllerProvider.notifier);
    final onBreak =
        ref.read(attendanceControllerProvider).activeRecord?.isOnBreak ?? false;
    if (onBreak) {
      await controller.endBreak();
    } else {
      await controller.startBreak();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final attendance = ref.watch(attendanceControllerProvider);
    final controller = ref.read(attendanceControllerProvider.notifier);
    final settings = ref.watch(settingsControllerProvider);
    final locale = settings.language.intlCode;

    final active = attendance.activeRecord;
    final now = attendance.nowUtc;
    final onBreak = active?.isOnBreak ?? false;
    final status = active == null
        ? WorkStatus.off
        : (onBreak ? WorkStatus.onBreak : WorkStatus.working);
    final statusLabel = switch (status) {
      WorkStatus.working => t.working,
      WorkStatus.onBreak => t.onBreak,
      WorkStatus.off => t.off,
    };
    final timer = active == null
        ? '00:00:00'
        : DateTimeUtils.formatDuration(active.netDurationAt(now));

    final todaySessions = attendance.records
        .where((r) => DateTimeUtils.isSameDay(r.checkInUtc.toLocal(), now.toLocal()))
        .toList()
      ..sort((a, b) => a.checkInUtc.compareTo(b.checkInUtc));

    final todayDur = controller.todayDuration;
    final target = Duration(minutes: (settings.dailyTargetHours * 60).round());
    final progress = target.inMinutes == 0
        ? 0.0
        : (todayDur.inMinutes / target.inMinutes).clamp(0.0, 1.0);
    final overtime = controller.overtimeToday(settings.dailyTargetHours);
    final todayShort = DateTimeUtils.formatShortDuration(todayDur,
        hours: t.hoursShort, minutes: t.minutesShort);
    final targetShort =
        '${settings.dailyTargetHours.toStringAsFixed(settings.dailyTargetHours.truncateToDouble() == settings.dailyTargetHours ? 0 : 1)}${t.hoursShort}';

    return Scaffold(
      appBar: AppBar(
        title: Text(t.navAttendance),
        actions: [
          IconButton(
            tooltip: t.viewHistory,
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            tooltip: t.addManual,
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SessionDetailScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxxl),
          children: [
            _HeroCard(
              timer: timer,
              status: status,
              statusLabel: statusLabel,
              subtitle: active == null ? t.readyToWork : t.liveDuration,
              progress: progress,
              progressLabel: progress >= 1
                  ? t.targetReached
                  : t.dailyTargetProgress(todayShort, targetShort),
              targetReached: progress >= 1,
              actionPanel: _ActionPanel(
                todayLabel: t.todayHours,
                todayValue: todayShort,
                button: PrimaryButton(
                  label: active == null ? t.checkIn : t.checkOut,
                  icon: active == null
                      ? Icons.login_rounded
                      : Icons.logout_rounded,
                  busy: attendance.isLoading,
                  expand: false,
                  gradient: active == null
                      ? AppColors.brandGradient
                      : AppColors.dangerGradient,
                  onPressed: () => _toggleAttendance(context, ref),
                ),
                breakButton: active == null
                    ? null
                    : _BreakButton(
                        onBreak: onBreak,
                        tooltip: onBreak ? t.endBreak : t.startBreak,
                        onPressed: () => _toggleBreak(ref),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: t.todayHours,
                    value: todayShort,
                    icon: Icons.today_rounded,
                    accent: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatCard(
                    label: t.weekHours,
                    value: DateTimeUtils.formatShortDuration(
                        controller.weeklyDuration,
                        hours: t.hoursShort,
                        minutes: t.minutesShort),
                    icon: Icons.calendar_view_week_rounded,
                    accent: AppColors.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatCard(
                    label: t.overtime,
                    value: DateTimeUtils.formatShortDuration(overtime,
                        hours: t.hoursShort, minutes: t.minutesShort),
                    icon: Icons.bolt_rounded,
                    accent: AppColors.warning,
                    valueColor:
                        overtime > Duration.zero ? AppColors.warning : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: t.todayTimeline,
              trailing: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
                child: Text(t.seeAll),
              ),
            ),
            if (todaySessions.isEmpty)
              _EmptyTimeline(label: t.noSessionToday)
            else
              ...todaySessions.map(
                (record) =>
                    _TimelineTile(record: record, now: now, locale: locale, t: t),
              ),
          ],
        ),
      ),
    );
  }
}

/// The nebula hero: live timer, status, target progress, and the primary
/// check-in/out panel — everything for a shift in one card.
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.timer,
    required this.status,
    required this.statusLabel,
    required this.subtitle,
    required this.progress,
    required this.progressLabel,
    required this.targetReached,
    required this.actionPanel,
  });

  final String timer;
  final WorkStatus status;
  final String statusLabel;
  final String subtitle;
  final double progress;
  final String progressLabel;
  final bool targetReached;
  final Widget actionPanel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadius.rXl,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.nebulaGradient,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.nebulaGradient.last.withValues(alpha: 0.45),
            blurRadius: 36,
            offset: const Offset(0, 14),
            spreadRadius: -10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(status: status, label: statusLabel, glass: true),
          const SizedBox(height: AppSpacing.lg),
          Text(
            timer,
            style: AppTypography.mono(fontSize: 46, color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _ProgressPill(
            progress: progress,
            label: progressLabel,
            reached: targetReached,
          ),
          const SizedBox(height: AppSpacing.lg),
          actionPanel,
        ],
      ),
    );
  }
}

/// Frosted progress row inside the hero, like a live ticket.
class _ProgressPill extends StatelessWidget {
  const _ProgressPill({
    required this.progress,
    required this.label,
    required this.reached,
  });

  final double progress;
  final String label;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: AppRadius.rLg,
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          if (reached) ...[
            const Icon(Icons.verified_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: AppRadius.rPill,
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.22),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The inner panel holding today's total and the main action.
class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.todayLabel,
    required this.todayValue,
    required this.button,
    this.breakButton,
  });

  final String todayLabel;
  final String todayValue;
  final Widget button;
  final Widget? breakButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : const Color(0xF20D0C12),
        borderRadius: AppRadius.rLg,
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    todayValue,
                    maxLines: 1,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                Text(
                  todayLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          if (breakButton != null) ...[
            breakButton!,
            const SizedBox(width: AppSpacing.sm),
          ],
          button,
        ],
      ),
    );
  }
}

class _BreakButton extends StatelessWidget {
  const _BreakButton({
    required this.onBreak,
    required this.tooltip,
    required this.onPressed,
  });

  final bool onBreak;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = onBreak ? AppColors.success : AppColors.warning;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.16),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            height: 52,
            width: 52,
            child: Icon(
              onBreak ? Icons.play_arrow_rounded : Icons.pause_rounded,
              color: color,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.record,
    required this.now,
    required this.locale,
    required this.t,
  });

  final AttendanceRecord record;
  final DateTime now;
  final String locale;
  final AppStrings t;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final checkIn = record.checkInUtc.toLocal();
    final checkOut = record.checkOutUtc?.toLocal();
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rLg,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: record.isActive
                  ? AppColors.success.withValues(alpha: 0.16)
                  : (isLight
                      ? AppColors.primaryPale
                      : AppColors.primary.withValues(alpha: 0.18)),
              shape: BoxShape.circle,
            ),
            child: Icon(
              record.isActive ? Icons.play_arrow_rounded : Icons.check_rounded,
              color: record.isActive
                  ? AppColors.success
                  : (isLight ? AppColors.primaryDeep : AppColors.primarySoft),
              size: 21,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateTimeUtils.formatTime(checkIn, locale)} — '
                  '${checkOut == null ? t.active : DateTimeUtils.formatTime(checkOut, locale)}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(record.checkInLocation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Text(
            DateTimeUtils.formatShortDuration(record.netDurationAt(now),
                hours: t.hoursShort, minutes: t.minutesShort),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTimeline extends StatelessWidget {
  const _EmptyTimeline({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      child: Row(
        children: [
          Icon(Icons.nights_stay_rounded,
              color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
