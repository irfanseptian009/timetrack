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

  Duration get todayDuration {
    final nowLocal = state.nowUtc.toLocal();
    final start = DateTimeUtils.startOfDay(nowLocal);
    final end = start.add(const Duration(days: 1));

    var total = Duration.zero;
    for (final record in state.records) {
      final checkIn = record.checkInUtc.toLocal();
      if (checkIn.isBefore(start) || !checkIn.isBefore(end)) continue;
      total += record.durationAt(state.nowUtc);
    }
    return total;
  }

  Duration get weeklyDuration {
    final nowLocal = state.nowUtc.toLocal();
    final start = DateTimeUtils.startOfWeek(nowLocal);
    final end = start.add(const Duration(days: 7));

    var total = Duration.zero;
    for (final record in state.records) {
      final checkIn = record.checkInUtc.toLocal();
      if (checkIn.isBefore(start) || !checkIn.isBefore(end)) continue;
      total += record.durationAt(state.nowUtc);
    }
    return total;
  }

  int get attendanceCountToday {
    final nowLocal = state.nowUtc.toLocal();
    return state.records
        .where((record) => DateTimeUtils.isSameDay(record.checkInUtc.toLocal(), nowLocal))
        .length;
  }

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
      final updated = active.copyWith(
        checkOutUtc: DateTime.now().toUtc(),
        checkOutLatitude: location.latitude,
        checkOutLongitude: location.longitude,
        checkOutLocation: location.placeName,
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
}
