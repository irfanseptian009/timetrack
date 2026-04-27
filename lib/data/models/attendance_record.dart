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
  final bool synced;

  bool get isActive => checkOutUtc == null;

  Duration durationAt(DateTime nowUtc) {
    final end = checkOutUtc ?? nowUtc;
    return end.difference(checkInUtc);
  }

  AttendanceRecord copyWith({
    DateTime? checkOutUtc,
    double? checkOutLatitude,
    double? checkOutLongitude,
    String? checkOutLocation,
    bool? synced,
  }) {
    return AttendanceRecord(
      id: id,
      checkInUtc: checkInUtc,
      checkInLatitude: checkInLatitude,
      checkInLongitude: checkInLongitude,
      checkInLocation: checkInLocation,
      checkOutUtc: checkOutUtc ?? this.checkOutUtc,
      checkOutLatitude: checkOutLatitude ?? this.checkOutLatitude,
      checkOutLongitude: checkOutLongitude ?? this.checkOutLongitude,
      checkOutLocation: checkOutLocation ?? this.checkOutLocation,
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
      synced: map['synced'] as bool? ?? false,
    );
  }
}
