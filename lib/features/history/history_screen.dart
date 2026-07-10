import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/i18n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/attendance_record.dart';
import '../../widgets/empty_state.dart';
import '../attendance/session_detail_screen.dart';

enum _HistoryView { calendar, timeline }

enum _Filter { today, weekly, monthly }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _HistoryView _view = _HistoryView.calendar;
  _Filter _filter = _Filter.today;
  late DateTime _visibleMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDay = DateTimeUtils.startOfDay(now);
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final attendance = ref.watch(attendanceControllerProvider);
    final locale = ref.watch(settingsControllerProvider).language.intlCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.navHistory),
        actions: [
          IconButton(
            tooltip: t.addManual,
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SessionDetailScreen(initialDate: _selectedDay),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
              child: SegmentedButton<_HistoryView>(
                segments: [
                  ButtonSegment(
                    value: _HistoryView.calendar,
                    icon: const Icon(Icons.calendar_month_rounded, size: 18),
                    label: Text(t.calendar),
                  ),
                  ButtonSegment(
                    value: _HistoryView.timeline,
                    icon: const Icon(Icons.view_agenda_rounded, size: 18),
                    label: Text(t.timeline),
                  ),
                ],
                selected: {_view},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _view = s.first),
              ),
            ),
            Expanded(
              child: _view == _HistoryView.calendar
                  ? _buildCalendar(attendance.records, attendance.nowUtc, locale, t)
                  : _buildTimeline(attendance.records, attendance.nowUtc, locale, t),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Calendar view ----

  Widget _buildCalendar(
    List<AttendanceRecord> records,
    DateTime nowUtc,
    String locale,
    AppStrings t,
  ) {
    final theme = Theme.of(context);
    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1; // Mon=1

    // Net hours per day in the visible month.
    final dayHours = <int, double>{};
    for (final r in records) {
      final local = r.checkInUtc.toLocal();
      if (local.year == _visibleMonth.year && local.month == _visibleMonth.month) {
        dayHours[local.day] =
            (dayHours[local.day] ?? 0) + r.netDurationAt(nowUtc).inMinutes / 60.0;
      }
    }
    final maxHours = dayHours.values.fold<double>(0, (m, v) => v > m ? v : m);

    final selectedSessions = records
        .where((r) => DateTimeUtils.isSameDay(r.checkInUtc.toLocal(), _selectedDay))
        .toList()
      ..sort((a, b) => a.checkInUtc.compareTo(b.checkInUtc));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxxl),
      children: [
        Row(
          children: [
            Text(DateTimeUtils.formatMonthYear(_visibleMonth, locale),
                style: theme.textTheme.titleMedium),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => setState(() => _visibleMonth =
                  DateTime(_visibleMonth.year, _visibleMonth.month - 1)),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => setState(() => _visibleMonth =
                  DateTime(_visibleMonth.year, _visibleMonth.month + 1)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (var i = 1; i <= 7; i++)
              Expanded(
                child: Center(
                  child: Text(t.weekdayShort(i),
                      style: theme.textTheme.labelMedium),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: leadingBlanks + daysInMonth,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            if (index < leadingBlanks) return const SizedBox.shrink();
            final day = index - leadingBlanks + 1;
            final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);
            final hours = dayHours[day] ?? 0;
            final isSelected = DateTimeUtils.isSameDay(date, _selectedDay);
            final isToday = DateTimeUtils.isSameDay(date, DateTime.now());
            final intensity = maxHours <= 0 ? 0.0 : (hours / maxHours);

            final ink = theme.colorScheme.tertiary;
            final onInk = theme.colorScheme.onTertiary;
            return GestureDetector(
              onTap: () => setState(() => _selectedDay = date),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  color: isSelected
                      ? ink
                      : hours > 0
                          ? AppColors.primary
                              .withValues(alpha: 0.10 + intensity * 0.30)
                          : theme.colorScheme.surface,
                  borderRadius: AppRadius.rSm,
                  border: isToday && !isSelected
                      ? Border.all(color: AppColors.primary, width: 1.6)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isSelected ? onInk : null,
                        fontWeight:
                            hours > 0 || isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (hours > 0) ...[
                      const SizedBox(height: 2),
                      Container(
                        height: 4,
                        width: 4,
                        decoration: BoxDecoration(
                          color: isSelected ? onInk : AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          t.sessionsOn(DateTimeUtils.formatDate(_selectedDay, locale)),
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (selectedSessions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(t.tapDayHint, style: theme.textTheme.bodySmall),
          )
        else
          ...selectedSessions.map(
              (r) => _SessionCard(record: r, nowUtc: nowUtc, locale: locale, t: t)),
      ],
    );
  }

  // ---- Timeline view ----

  Widget _buildTimeline(
    List<AttendanceRecord> records,
    DateTime nowUtc,
    String locale,
    AppStrings t,
  ) {
    final now = nowUtc.toLocal();
    final filtered = switch (_filter) {
      _Filter.today =>
        records.where((r) => DateTimeUtils.isSameDay(r.checkInUtc.toLocal(), now)).toList(),
      _Filter.weekly => records.where((r) {
          final local = r.checkInUtc.toLocal();
          final start = DateTimeUtils.startOfWeek(now);
          return !local.isBefore(start) && local.isBefore(start.add(const Duration(days: 7)));
        }).toList(),
      _Filter.monthly => records.where((r) {
          final local = r.checkInUtc.toLocal();
          return local.year == now.year && local.month == now.month;
        }).toList(),
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
          child: SegmentedButton<_Filter>(
            segments: [
              ButtonSegment(value: _Filter.today, label: Text(t.filterToday)),
              ButtonSegment(value: _Filter.weekly, label: Text(t.filterWeekly)),
              ButtonSegment(value: _Filter.monthly, label: Text(t.filterMonthly)),
            ],
            selected: {_filter},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _filter = s.first),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyState(icon: Icons.event_busy_rounded, message: t.noRecords)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxxl),
                  children: filtered
                      .map((r) =>
                          _SessionCard(record: r, nowUtc: nowUtc, locale: locale, t: t))
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.record,
    required this.nowUtc,
    required this.locale,
    required this.t,
  });

  final AttendanceRecord record;
  final DateTime nowUtc;
  final String locale;
  final AppStrings t;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final checkIn = record.checkInUtc.toLocal();
    final checkOut = record.checkOutUtc?.toLocal();

    final isLight = theme.brightness == Brightness.light;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rLg,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.rLg,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => SessionDetailScreen(record: record)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(DateTimeUtils.formatDate(checkIn, locale),
                        style: theme.textTheme.titleSmall),
                    const SizedBox(width: AppSpacing.sm),
                    if (record.manual)
                      _MiniTag(label: t.manualBadge, color: AppColors.info),
                    if (record.isActive)
                      _MiniTag(label: t.active, color: AppColors.success),
                    const Spacer(),
                    Text(
                      DateTimeUtils.formatShortDuration(record.netDurationAt(nowUtc),
                          hours: t.hoursShort, minutes: t.minutesShort),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    _TimeChip(
                      icon: Icons.login_rounded,
                      color: AppColors.success,
                      text: DateTimeUtils.formatTime(checkIn, locale),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _TimeChip(
                      icon: Icons.logout_rounded,
                      color: AppColors.danger,
                      text: checkOut == null
                          ? '—'
                          : DateTimeUtils.formatTime(checkOut, locale),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(Icons.place_outlined,
                        size: 14, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(record.checkInLocation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.rSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(text, style: theme.textTheme.labelMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: AppRadius.rPill,
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w700)),
    );
  }
}
