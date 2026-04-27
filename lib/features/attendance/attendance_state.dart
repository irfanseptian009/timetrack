import '../../data/models/attendance_record.dart';

class AttendanceState {
  const AttendanceState({
    required this.records,
    required this.nowUtc,
    required this.isLoading,
    this.error,
  });

  final List<AttendanceRecord> records;
  final DateTime nowUtc;
  final bool isLoading;
  final String? error;

  AttendanceRecord? get activeRecord {
    for (final record in records) {
      if (record.isActive) return record;
    }
    return null;
  }

  AttendanceState copyWith({
    List<AttendanceRecord>? records,
    DateTime? nowUtc,
    bool? isLoading,
    String? error,
  }) {
    return AttendanceState(
      records: records ?? this.records,
      nowUtc: nowUtc ?? this.nowUtc,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  factory AttendanceState.initial() {
    return AttendanceState(
      records: const [],
      nowUtc: DateTime.now().toUtc(),
      isLoading: false,
    );
  }
}
