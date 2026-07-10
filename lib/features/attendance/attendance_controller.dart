import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/providers/app_providers.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/attendance_record.dart';
import 'attendance_state.dart';

class AttendanceController extends StateNotifier<AttendanceState> {
  AttendanceController(this.ref) : super(AttendanceState.initial()) {
    _load();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(nowUtc: DateTime.now().toUtc());
    });
  }

  final Ref ref;
  final _uuid = const Uuid();
  late final Timer _timer;

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _load() {
    final records = ref.read(attendanceRepositoryProvider).getAllRecords();
    state = state.copyWith(records: records, error: null);
  }

  void reload() => _load();

  // ---- Aggregates (all net of breaks) ----

  Duration _sumBetween(DateTime startLocal, DateTime endLocal) {
    var total = Duration.zero;
    for (final record in state.records) {
      final checkIn = record.checkInUtc.toLocal();
      if (checkIn.isBefore(startLocal) || !checkIn.isBefore(endLocal)) continue;
      total += record.netDurationAt(state.nowUtc);
    }
    return total;
  }

  Duration get todayDuration {
    final start = DateTimeUtils.startOfDay(state.nowUtc.toLocal());
    return _sumBetween(start, start.add(const Duration(days: 1)));
  }

  Duration get weeklyDuration {
    final start = DateTimeUtils.startOfWeek(state.nowUtc.toLocal());
    return _sumBetween(start, start.add(const Duration(days: 7)));
  }

  int get attendanceCountToday {
    final nowLocal = state.nowUtc.toLocal();
    return state.records
        .where((r) => DateTimeUtils.isSameDay(r.checkInUtc.toLocal(), nowLocal))
        .length;
  }

  Duration overtimeToday(double targetHours) {
    final diff = todayDuration - Duration(minutes: (targetHours * 60).round());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Net worked duration per weekday (Mon..Sun) for the current week.
  List<Duration> get weeklySeries {
    final start = DateTimeUtils.startOfWeek(state.nowUtc.toLocal());
    final series = List<Duration>.filled(7, Duration.zero);
    for (final record in state.records) {
      final checkIn = record.checkInUtc.toLocal();
      final dayIndex = checkIn.difference(start).inDays;
      if (dayIndex < 0 || dayIndex > 6) continue;
      series[dayIndex] += record.netDurationAt(state.nowUtc);
    }
    return series;
  }

  /// Total net hours for each of the last 4 weeks (oldest first).
  List<double> get fourWeekTrend {
    final thisWeekStart = DateTimeUtils.startOfWeek(state.nowUtc.toLocal());
    final result = <double>[];
    for (var w = 3; w >= 0; w--) {
      final start = thisWeekStart.subtract(Duration(days: 7 * w));
      final end = start.add(const Duration(days: 7));
      final total = _sumBetween(start, end);
      result.add(total.inMinutes / 60.0);
    }
    return result;
  }

  /// Consecutive days (ending today or yesterday) with at least one session.
  int get attendanceStreak {
    final days = state.records
        .map((r) => DateTimeUtils.startOfDay(r.checkInUtc.toLocal()))
        .toSet();
    if (days.isEmpty) return 0;

    var cursor = DateTimeUtils.startOfDay(state.nowUtc.toLocal());
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Average check-in time of day, or null if there are no records.
  Duration? get avgCheckInTimeOfDay {
    if (state.records.isEmpty) return null;
    var totalMinutes = 0;
    for (final record in state.records) {
      final local = record.checkInUtc.toLocal();
      totalMinutes += local.hour * 60 + local.minute;
    }
    return Duration(minutes: (totalMinutes / state.records.length).round());
  }

  Duration get longestSession {
    var longest = Duration.zero;
    for (final record in state.records) {
      final d = record.netDurationAt(state.nowUtc);
      if (d > longest) longest = d;
    }
    return longest;
  }

  /// Weekday index (1..7) with the most net hours this month, or null.
  int? get mostProductiveWeekday {
    final now = state.nowUtc.toLocal();
    final totals = <int, Duration>{};
    for (final record in state.records) {
      final local = record.checkInUtc.toLocal();
      if (local.year != now.year || local.month != now.month) continue;
      totals[local.weekday] =
          (totals[local.weekday] ?? Duration.zero) + record.netDurationAt(state.nowUtc);
    }
    if (totals.isEmpty) return null;
    return totals.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  // ---- Mutations ----

  Future<String?> checkIn() async {
    if (state.activeRecord != null) return 'You are already checked in.';

    state = state.copyWith(isLoading: true, error: null);
    try {
      final location = await ref.read(locationServiceProvider).getCurrentSnapshot();
      final record = AttendanceRecord(
        id: _uuid.v4(),
        checkInUtc: DateTime.now().toUtc(),
        checkInLatitude: location.latitude,
        checkInLongitude: location.longitude,
        checkInLocation: location.placeName,
      );
      await ref.read(attendanceRepositoryProvider).saveRecord(record);
      _load();
      return null;
    } catch (error) {
      state = state.copyWith(error: error.toString());
      return error.toString();
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<String?> checkOut() async {
    final active = state.activeRecord;
    if (active == null) return 'You are not currently working.';

    state = state.copyWith(isLoading: true, error: null);
    try {
      final location = await ref.read(locationServiceProvider).getCurrentSnapshot();
      final now = DateTime.now().toUtc();
      // Close any open break before checking out.
      final closedBreaks = active.breaks
          .map((b) => b.isOpen ? b.copyWith(endUtc: now) : b)
          .toList();
      final updated = active.copyWith(
        checkOutUtc: now,
        checkOutLatitude: location.latitude,
        checkOutLongitude: location.longitude,
        checkOutLocation: location.placeName,
        breaks: closedBreaks,
      );
      await ref.read(attendanceRepositoryProvider).saveRecord(updated);
      _load();
      return null;
    } catch (error) {
      state = state.copyWith(error: error.toString());
      return error.toString();
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<String?> startBreak() async {
    final active = state.activeRecord;
    if (active == null) return 'You are not currently working.';
    if (active.isOnBreak) return null;
    final updated = active.copyWith(
      breaks: [...active.breaks, AttendanceBreak(startUtc: DateTime.now().toUtc())],
    );
    await ref.read(attendanceRepositoryProvider).saveRecord(updated);
    _load();
    return null;
  }

  Future<String?> endBreak() async {
    final active = state.activeRecord;
    if (active == null || !active.isOnBreak) return null;
    final now = DateTime.now().toUtc();
    final updated = active.copyWith(
      breaks: active.breaks
          .map((b) => b.isOpen ? b.copyWith(endUtc: now) : b)
          .toList(),
    );
    await ref.read(attendanceRepositoryProvider).saveRecord(updated);
    _load();
    return null;
  }

  Future<void> addManualRecord({
    required DateTime checkInLocal,
    required DateTime checkOutLocal,
    String location = 'Manual entry',
    String? note,
  }) async {
    final record = AttendanceRecord(
      id: _uuid.v4(),
      checkInUtc: checkInLocal.toUtc(),
      checkInLatitude: 0,
      checkInLongitude: 0,
      checkInLocation: location,
      checkOutUtc: checkOutLocal.toUtc(),
      checkOutLatitude: 0,
      checkOutLongitude: 0,
      checkOutLocation: location,
      note: note,
      manual: true,
    );
    await ref.read(attendanceRepositoryProvider).saveRecord(record);
    _load();
  }

  Future<void> updateRecord(AttendanceRecord record) async {
    await ref.read(attendanceRepositoryProvider).saveRecord(record);
    _load();
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(attendanceRepositoryProvider).deleteRecord(id);
    _load();
  }
}
