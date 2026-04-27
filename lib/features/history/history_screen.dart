import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/attendance_record.dart';

enum HistoryFilter { today, weekly, monthly }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  HistoryFilter _filter = HistoryFilter.today;

  @override
  Widget build(BuildContext context) {
    final attendance = ref.watch(attendanceControllerProvider);
    final records = _applyFilter(attendance.records, attendance.nowUtc.toLocal());

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: SegmentedButton<HistoryFilter>(
                segments: const [
                  ButtonSegment(value: HistoryFilter.today, label: Text('Today')),
                  ButtonSegment(value: HistoryFilter.weekly, label: Text('Weekly')),
                  ButtonSegment(value: HistoryFilter.monthly, label: Text('Monthly')),
                ],
                selected: {_filter},
                onSelectionChanged: (selection) {
                  setState(() => _filter = selection.first);
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: records.isEmpty
                  ? const Center(child: Text('No attendance records.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = records[index];
                        final checkIn = item.checkInUtc.toLocal();
                        final checkOut = item.checkOutUtc?.toLocal();

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateTimeUtils.formatDate(checkIn),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text('Time In: ${DateTimeUtils.formatTime(checkIn)}'),
                                Text(
                                  'Time Out: ${checkOut == null ? '-' : DateTimeUtils.formatTime(checkOut)}',
                                ),
                                Text(
                                  'Duration: ${DateTimeUtils.formatDuration(item.durationAt(attendance.nowUtc))}',
                                ),
                                const SizedBox(height: 6),
                                Text('Location In: ${item.checkInLocation}'),
                                if (item.checkOutLocation != null)
                                  Text('Location Out: ${item.checkOutLocation}'),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<AttendanceRecord> _applyFilter(List<AttendanceRecord> records, DateTime now) {
    return switch (_filter) {
      HistoryFilter.today => records
          .where((r) => DateTimeUtils.isSameDay(r.checkInUtc.toLocal(), now))
          .toList(),
      HistoryFilter.weekly => records.where((record) {
          final local = record.checkInUtc.toLocal();
          final start = DateTimeUtils.startOfWeek(now);
          final end = start.add(const Duration(days: 7));
          return !local.isBefore(start) && local.isBefore(end);
        }).toList(),
      HistoryFilter.monthly => records.where((record) {
          final local = record.checkInUtc.toLocal();
          return local.year == now.year && local.month == now.month;
        }).toList(),
    };
  }
}
