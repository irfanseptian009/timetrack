/// A paused interval within a work session.
class AttendanceBreak {
  const AttendanceBreak({required this.startUtc, this.endUtc});

  final DateTime startUtc;
  final DateTime? endUtc;

  bool get isOpen => endUtc == null;

  Duration durationAt(DateTime nowUtc) =>
      (endUtc ?? nowUtc).difference(startUtc);

  AttendanceBreak copyWith({DateTime? endUtc}) =>
      AttendanceBreak(startUtc: startUtc, endUtc: endUtc ?? this.endUtc);

  Map<String, dynamic> toMap() => {
        'startUtc': startUtc.toIso8601String(),
        'endUtc': endUtc?.toIso8601String(),
      };

  factory AttendanceBreak.fromMap(Map<dynamic, dynamic> map) => AttendanceBreak(
        startUtc: DateTime.parse(map['startUtc'] as String).toUtc(),
        endUtc: map['endUtc'] != null
            ? DateTime.parse(map['endUtc'] as String).toUtc()
            : null,
      );
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.checkInUtc,
    required this.checkInLatitude,
    required this.checkInLongitude,
    required this.checkInLocation,
    this.checkOutUtc,
    this.checkOutLatitude,
    this.checkOutLongitude,
    this.checkOutLocation,
    this.breaks = const [],
    this.note,
    this.manual = false,
    this.synced = false,
  });

  final String id;
  final DateTime checkInUtc;
  final DateTime? checkOutUtc;
  final double checkInLatitude;
  final double checkInLongitude;
  final String checkInLocation;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final String? checkOutLocation;
  final List<AttendanceBreak> breaks;
  final String? note;
  final bool manual;
  final bool synced;

  bool get isActive => checkOutUtc == null;

  bool get isOnBreak => breaks.any((b) => b.isOpen);

  /// Total time between check-in and check-out (or now while active).
  Duration grossDurationAt(DateTime nowUtc) {
    final end = checkOutUtc ?? nowUtc;
    return end.difference(checkInUtc);
  }

  /// Sum of all break intervals.
  Duration breakDurationAt(DateTime nowUtc) {
    var total = Duration.zero;
    for (final b in breaks) {
      total += b.durationAt(nowUtc);
    }
    return total;
  }

  /// Worked time excluding breaks. This is the value used everywhere for hours.
  Duration netDurationAt(DateTime nowUtc) {
    final net = grossDurationAt(nowUtc) - breakDurationAt(nowUtc);
    return net.isNegative ? Duration.zero : net;
  }

  /// Kept for backward compatibility — now returns the net (worked) duration.
  Duration durationAt(DateTime nowUtc) => netDurationAt(nowUtc);

  AttendanceRecord copyWith({
    DateTime? checkInUtc,
    DateTime? checkOutUtc,
    double? checkInLatitude,
    double? checkInLongitude,
    String? checkInLocation,
    double? checkOutLatitude,
    double? checkOutLongitude,
    String? checkOutLocation,
    List<AttendanceBreak>? breaks,
    String? note,
    bool? manual,
    bool? synced,
  }) {
    return AttendanceRecord(
      id: id,
      checkInUtc: checkInUtc ?? this.checkInUtc,
      checkInLatitude: checkInLatitude ?? this.checkInLatitude,
      checkInLongitude: checkInLongitude ?? this.checkInLongitude,
      checkInLocation: checkInLocation ?? this.checkInLocation,
      checkOutUtc: checkOutUtc ?? this.checkOutUtc,
      checkOutLatitude: checkOutLatitude ?? this.checkOutLatitude,
      checkOutLongitude: checkOutLongitude ?? this.checkOutLongitude,
      checkOutLocation: checkOutLocation ?? this.checkOutLocation,
      breaks: breaks ?? this.breaks,
      note: note ?? this.note,
      manual: manual ?? this.manual,
      synced: synced ?? this.synced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'checkInUtc': checkInUtc.toIso8601String(),
      'checkOutUtc': checkOutUtc?.toIso8601String(),
      'checkInLatitude': checkInLatitude,
      'checkInLongitude': checkInLongitude,
      'checkInLocation': checkInLocation,
      'checkOutLatitude': checkOutLatitude,
      'checkOutLongitude': checkOutLongitude,
      'checkOutLocation': checkOutLocation,
      'breaks': breaks.map((b) => b.toMap()).toList(),
      'note': note,
      'manual': manual,
      'synced': synced,
    };
  }

  factory AttendanceRecord.fromMap(Map<dynamic, dynamic> map) {
    return AttendanceRecord(
      id: map['id'] as String,
      checkInUtc: DateTime.parse(map['checkInUtc'] as String).toUtc(),
      checkOutUtc: map['checkOutUtc'] != null
          ? DateTime.parse(map['checkOutUtc'] as String).toUtc()
          : null,
      checkInLatitude: (map['checkInLatitude'] as num).toDouble(),
      checkInLongitude: (map['checkInLongitude'] as num).toDouble(),
      checkInLocation: map['checkInLocation'] as String? ?? 'Unknown area',
      checkOutLatitude: (map['checkOutLatitude'] as num?)?.toDouble(),
      checkOutLongitude: (map['checkOutLongitude'] as num?)?.toDouble(),
      checkOutLocation: map['checkOutLocation'] as String?,
      breaks: (map['breaks'] as List?)
              ?.whereType<Map>()
              .map(AttendanceBreak.fromMap)
              .toList() ??
          const [],
      note: map['note'] as String?,
      manual: map['manual'] as bool? ?? false,
      synced: map['synced'] as bool? ?? false,
    );
  }
}
