import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/services/ad_service.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/attendance_record.dart';
import '../../widgets/stat_card.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _adTriggered = false;
  bool _exporting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_adTriggered) return;
    _adTriggered = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adServiceProvider).tryShowInterstitial(AdTrigger.reports);
    });
  }

  @override
  Widget build(BuildContext context) {
    final attendance = ref.watch(attendanceControllerProvider);
    final now = attendance.nowUtc.toLocal();
    final monthRecords = attendance.records
        .where(
          (record) =>
              record.checkInUtc.toLocal().year == now.year &&
              record.checkInUtc.toLocal().month == now.month,
        )
        .toList();

    final completed = monthRecords.where((record) => !record.isActive).length;
    final totalDuration = monthRecords.fold<Duration>(
      Duration.zero,
      (value, item) => value + item.durationAt(attendance.nowUtc),
    );

    final weeklyBreakdown = _buildWeekdayBreakdown(monthRecords, attendance.nowUtc);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            SizedBox(
              height: 130,
              child: Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Month Hours',
                      value: DateTimeUtils.formatDuration(totalDuration),
                      icon: Icons.timer_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Sessions',
                      value: monthRecords.length.toString(),
                      icon: Icons.list_alt_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Completed',
                      value: completed.toString(),
                      icon: Icons.check_circle_rounded,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _exporting
                        ? null
                        : () => _exportCsv(monthRecords, attendance.nowUtc),
                    icon: const Icon(Icons.table_view_rounded),
                    label: const Text('Export CSV'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _exporting
                        ? null
                        : () => _exportPdf(monthRecords, attendance.nowUtc),
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text('Export PDF'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Weekly Summary', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...weeklyBreakdown.entries.map(
              (entry) => Card(
                child: ListTile(
                  dense: true,
                  title: Text(entry.key),
                  trailing: Text(DateTimeUtils.formatDuration(entry.value)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, Duration> _buildWeekdayBreakdown(
    List<AttendanceRecord> records,
    DateTime nowUtc,
  ) {
    final map = {
      'Mon': Duration.zero,
      'Tue': Duration.zero,
      'Wed': Duration.zero,
      'Thu': Duration.zero,
      'Fri': Duration.zero,
      'Sat': Duration.zero,
      'Sun': Duration.zero,
    };

    for (final record in records) {
      final local = record.checkInUtc.toLocal();
      final key = switch (local.weekday) {
        DateTime.monday => 'Mon',
        DateTime.tuesday => 'Tue',
        DateTime.wednesday => 'Wed',
        DateTime.thursday => 'Thu',
        DateTime.friday => 'Fri',
        DateTime.saturday => 'Sat',
        _ => 'Sun',
      };

      map[key] = map[key]! + record.durationAt(nowUtc);
    }

    return map;
  }

  Future<void> _exportCsv(List<AttendanceRecord> records, DateTime nowUtc) async {
    setState(() => _exporting = true);
    try {
      final exportService = ref.read(exportServiceProvider);
      final path = await exportService.exportCsv(records: records, nowUtc: nowUtc);
      await exportService.shareFile(path);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('CSV export is ready.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('CSV export failed: $error')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportPdf(List<AttendanceRecord> records, DateTime nowUtc) async {
    setState(() => _exporting = true);
    try {
      final exportService = ref.read(exportServiceProvider);
      final path = await exportService.exportPdf(records: records, nowUtc: nowUtc);
      await exportService.shareFile(path);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('PDF export is ready.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('PDF export failed: $error')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }
}
