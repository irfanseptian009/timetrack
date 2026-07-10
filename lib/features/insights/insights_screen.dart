import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/attendance_record.dart';
import '../../data/models/work_photo_record.dart';
import '../../widgets/charts/bar_chart.dart';
import '../../widgets/charts/progress_ring.dart';
import '../../widgets/charts/sparkline.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

/// Monthly photo goal used when the attendance tracker is off — an
/// approachable target for a solo field worker.
const _photoMonthlyGoal = 60;

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  BannerAd? _bannerAd;
  bool _bannerReady = false;
  bool _exporting = false;

  static const _palette = [
    AppColors.primary,
    AppColors.accent,
    AppColors.info,
    AppColors.warning,
    AppColors.primarySoft,
  ];

  @override
  void initState() {
    super.initState();
    _bannerAd = ref.read(adServiceProvider).createDashboardBanner(
          onLoaded: () {
            if (mounted) setState(() => _bannerReady = true);
          },
        );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  List<AttendanceRecord> _monthRecords(List<AttendanceRecord> records, DateTime now) {
    return records.where((r) {
      final local = r.checkInUtc.toLocal();
      return local.year == now.year && local.month == now.month;
    }).toList();
  }

  Future<void> _exportCsv(List<AttendanceRecord> records, DateTime nowUtc) async {
    final t = ref.read(stringsProvider);
    setState(() => _exporting = true);
    try {
      final service = ref.read(exportServiceProvider);
      final path = await service.exportCsv(records: records, nowUtc: nowUtc);
      await service.shareFile(path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.csvReady)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.exportFailed('$e'))));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportPdf(List<AttendanceRecord> records, DateTime nowUtc) async {
    final t = ref.read(stringsProvider);
    setState(() => _exporting = true);
    try {
      final service = ref.read(exportServiceProvider);
      final path = await service.exportPdf(records: records, nowUtc: nowUtc);
      await service.shareFile(path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.pdfReady)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.exportFailed('$e'))));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final attendance = ref.watch(attendanceControllerProvider);
    final controller = ref.read(attendanceControllerProvider.notifier);
    final photos = ref.watch(photoControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final locale = settings.language.intlCode;
    final attendanceOn = settings.attendanceEnabled;

    final now = attendance.nowUtc.toLocal();
    final monthRecords = _monthRecords(attendance.records, now);
    final monthTotal = monthRecords.fold<Duration>(
        Duration.zero, (v, r) => v + r.netDurationAt(attendance.nowUtc));

    // Weekly bars (attendance mode).
    final weekly = controller.weeklySeries;
    final todayWeekday = now.weekday;
    final bars = [
      for (var i = 0; i < 7; i++)
        BarChartDatum(
          label: t.weekdayShort(i + 1),
          value: weekly[i].inMinutes / 60.0,
          highlight: i + 1 == todayWeekday,
        ),
    ];

    // Photo activity (photo-first mode).
    final monthPhotoCount = photos.items.where((p) {
      final local = p.capturedAtUtc.toLocal();
      return local.year == now.year && local.month == now.month;
    }).length;
    final weekStart = DateTimeUtils.startOfWeek(now);
    final weekEnd = weekStart.add(const Duration(days: 7));
    final photoCounts = List<int>.filled(7, 0);
    for (final p in photos.items) {
      final local = p.capturedAtUtc.toLocal();
      if (!local.isBefore(weekStart) && local.isBefore(weekEnd)) {
        photoCounts[local.weekday - 1]++;
      }
    }
    final weekPhotoCount = photoCounts.fold<int>(0, (a, b) => a + b);
    final photoBars = [
      for (var i = 0; i < 7; i++)
        BarChartDatum(
          label: t.weekdayShort(i + 1),
          value: photoCounts[i].toDouble(),
          highlight: i + 1 == todayWeekday,
        ),
    ];

    // Top projects with a 4-week activity sparkline.
    final byProject = <String, List<WorkPhotoRecord>>{};
    for (final p in photos.items) {
      final key = p.projectName ?? t.noProject;
      byProject.putIfAbsent(key, () => []).add(p);
    }
    final topProjects = byProject.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    final thisWeekStart = DateTimeUtils.startOfWeek(now);
    List<double> weeklyCountsFor(List<WorkPhotoRecord> list) {
      return [
        for (var w = 3; w >= 0; w--)
          list
              .where((p) {
                final start = thisWeekStart.subtract(Duration(days: 7 * w));
                final end = start.add(const Duration(days: 7));
                final local = p.capturedAtUtc.toLocal();
                return !local.isBefore(start) && local.isBefore(end);
              })
              .length
              .toDouble(),
      ];
    }

    final avgCheckIn = controller.avgCheckInTimeOfDay;
    final productiveWeekday = controller.mostProductiveWeekday;

    // Goal ring content per mode.
    final todayDur = controller.todayDuration;
    final target = Duration(minutes: (settings.dailyTargetHours * 60).round());
    final dailyProgress =
        target.inMinutes == 0 ? 0.0 : (todayDur.inMinutes / target.inMinutes).clamp(0.0, 1.0);
    final photoGoalProgress = (monthPhotoCount / _photoMonthlyGoal).clamp(0.0, 1.0);
    final goalProgress = attendanceOn ? dailyProgress : photoGoalProgress;
    final goalTitle = attendanceOn ? t.dailyTarget : t.photoGoalTitle;
    final goalSubtitle = attendanceOn
        ? t.dailyTargetProgress(
            DateTimeUtils.formatShortDuration(todayDur,
                hours: t.hoursShort, minutes: t.minutesShort),
            '${settings.dailyTargetHours.toStringAsFixed(settings.dailyTargetHours.truncateToDouble() == settings.dailyTargetHours ? 0 : 1)}${t.hoursShort}',
          )
        : t.photoGoalProgress(monthPhotoCount, _photoMonthlyGoal);

    return Scaffold(
      appBar: AppBar(title: Text(t.insights)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxxl),
          children: [
            _BalanceHero(
              label: attendanceOn ? t.monthHours : t.monthPhotos,
              value: attendanceOn
                  ? DateTimeUtils.formatShortDuration(monthTotal,
                      hours: t.hoursShort, minutes: t.minutesShort)
                  : '$monthPhotoCount',
              subtitle: DateTimeUtils.formatMonthYear(now, locale),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: attendanceOn ? t.sessionsToday : t.projectsLabel,
                    value: attendanceOn
                        ? monthRecords.length.toString()
                        : '${topProjects.length}',
                    icon: attendanceOn ? Icons.list_alt_rounded : Icons.folder_rounded,
                    accent: AppColors.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatCard(
                    label: attendanceOn ? t.completed : t.clientsLabel,
                    value: attendanceOn
                        ? monthRecords.where((r) => !r.isActive).length.toString()
                        : '${photos.items.map((p) => p.clientName).whereType<String>().toSet().length}',
                    icon: attendanceOn
                        ? Icons.check_circle_outline_rounded
                        : Icons.badge_outlined,
                    accent: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatCard(
                    label: attendanceOn ? t.streak : t.photosToday,
                    value: attendanceOn
                        ? '${controller.attendanceStreak}'
                        : '${photos.items.where((p) => DateTimeUtils.isSameDay(p.capturedAtUtc.toLocal(), now)).length}',
                    icon: attendanceOn
                        ? Icons.local_fire_department_rounded
                        : Icons.today_rounded,
                    accent: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _ActivityCard(
              title: attendanceOn ? t.weeklyHours : t.photosPerDay,
              periodLabel: t.thisWeek,
              totalValue: attendanceOn
                  ? DateTimeUtils.formatShortDuration(controller.weeklyDuration,
                      hours: t.hoursShort, minutes: t.minutesShort)
                  : '$weekPhotoCount',
              chart: MiniBarChart(
                data: attendanceOn ? bars : photoBars,
                valueFormatter: attendanceOn
                    ? (v) => v < 0.1 ? '' : v.toStringAsFixed(1)
                    : (v) => v < 1 ? '' : v.toStringAsFixed(0),
              ),
            ),
            if (attendanceOn) ...[
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(title: t.monthlyTrend),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Sparkline(values: controller.fourWeekTrend),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var w = 4; w >= 1; w--)
                          Text('W-${w - 1 == 0 ? 'now' : (w - 1)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            _GoalRingCard(
              title: goalTitle,
              subtitle: goalSubtitle,
              progress: goalProgress,
              inProgressLabel: t.goalInProgressLabel,
              achievedLabel: t.goalAchievedLabel,
            ),
            if (attendanceOn) ...[
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(title: t.highlights),
              Row(
                children: [
                  Expanded(
                    child: _Highlight(
                      icon: Icons.event_available_rounded,
                      color: AppColors.accent,
                      value: productiveWeekday == null
                          ? '—'
                          : t.weekdayShort(productiveWeekday),
                      label: t.mostProductive,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _Highlight(
                      icon: Icons.wb_twilight_rounded,
                      color: AppColors.info,
                      value: avgCheckIn == null
                          ? '—'
                          : '${avgCheckIn.inHours.toString().padLeft(2, '0')}:${avgCheckIn.inMinutes.remainder(60).toString().padLeft(2, '0')}',
                      label: t.avgCheckIn,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _Highlight(
                      icon: Icons.hourglass_bottom_rounded,
                      color: AppColors.primarySoft,
                      value: DateTimeUtils.formatShortDuration(controller.longestSession,
                          hours: t.hoursShort, minutes: t.minutesShort),
                      label: t.longestSession,
                    ),
                  ),
                ],
              ),
            ],
            if (topProjects.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(title: t.projectBreakdown, subtitle: t.topProjectsSpark),
              SizedBox(
                height: 128,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: topProjects.length.clamp(0, 6),
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final entry = topProjects[index];
                    return _ProjectMiniCard(
                      name: entry.key,
                      count: entry.value.length,
                      color: _palette[index % _palette.length],
                      trend: weeklyCountsFor(entry.value),
                    );
                  },
                ),
              ),
            ],
            if (attendanceOn) ...[
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _exporting
                          ? null
                          : () => _exportCsv(monthRecords, attendance.nowUtc),
                      icon: const Icon(Icons.table_view_rounded),
                      label: Text(t.exportCsv),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _exporting
                          ? null
                          : () => _exportPdf(monthRecords, attendance.nowUtc),
                      icon: const Icon(Icons.picture_as_pdf_rounded),
                      label: Text(t.exportPdf),
                    ),
                  ),
                ],
              ),
            ],
            if (_bannerReady && _bannerAd != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: SizedBox(
                  height: _bannerAd!.size.height.toDouble(),
                  width: _bannerAd!.size.width.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Balance-style hero: a huge number up top, like a fintech dashboard.
class _BalanceHero extends StatelessWidget {
  const _BalanceHero({required this.label, required this.value, required this.subtitle});

  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -30,
          left: -20,
          child: Container(
            height: 170,
            width: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.22),
                  AppColors.primary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 6),
              Text(
                value,
                style: AppTypography.mono(
                  fontSize: 42,
                  color: theme.colorScheme.onSurface,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Money spent"-style card: title, period pill + total, then a bar chart.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.title,
    required this.periodLabel,
    required this.totalValue,
    required this.chart,
  });

  final String title;
  final String periodLabel;
  final String totalValue;
  final Widget chart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rLg,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? Colors.white.withValues(alpha: 0.06)
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: AppRadius.rPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 12, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 5),
                    Text(periodLabel,
                        style: theme.textTheme.labelMedium?.copyWith(fontSize: 11)),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                totalValue,
                style: AppTypography.mono(fontSize: 19, color: theme.colorScheme.onSurface),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          chart,
        ],
      ),
    );
  }
}

/// "Goal is in Progress"-style card: text block on the left, gradient ring
/// with a centered percentage on the right.
class _GoalRingCard extends StatelessWidget {
  const _GoalRingCard({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.inProgressLabel,
    required this.achievedLabel,
  });

  final String title;
  final String subtitle;
  final double progress;
  final String inProgressLabel;
  final String achievedLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final reached = progress >= 1;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rLg,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 5),
                  decoration: BoxDecoration(
                    color: (reached ? AppColors.success : AppColors.primary)
                        .withValues(alpha: 0.14),
                    borderRadius: AppRadius.rPill,
                  ),
                  child: Text(
                    reached ? achievedLabel : inProgressLabel,
                    style: TextStyle(
                      color: reached ? AppColors.success : AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          ProgressRing(
            progress: progress,
            centerText: '${(progress * 100).round()}%',
            gradientColors: reached
                ? const [AppColors.accentSoft, AppColors.success]
                : const [AppColors.accentSoft, AppColors.primary],
          ),
        ],
      ),
    );
  }
}

class _ProjectMiniCard extends StatelessWidget {
  const _ProjectMiniCard({
    required this.name,
    required this.count,
    required this.color,
    required this.trend,
  });

  final String name;
  final int count;
  final Color color;
  final List<double> trend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      width: 152,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rLg,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 24,
                width: 24,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(
                  name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              fontFamily: AppTypography.monoFamily,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Sparkline(values: trend, height: 28, color: color),
        ],
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rLg,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isLight ? 0.14 : 0.20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(value,
              style: theme.textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          Text(label,
              style: theme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
