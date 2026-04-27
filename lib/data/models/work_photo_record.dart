class WorkPhotoRecord {
  const WorkPhotoRecord({
    required this.id,
    required this.imagePath,
    required this.capturedAtUtc,
    required this.latitude,
    required this.longitude,
    required this.placeName,
    this.note,
    this.projectName,
    this.clientName,
    this.tags = const [],
  });

  final String id;
  final String imagePath;
  final DateTime capturedAtUtc;
  final double latitude;
  final double longitude;
  final String placeName;
  final String? note;
  final String? projectName;
  final String? clientName;
  final List<String> tags;

  WorkPhotoRecord copyWith({
    String? note,
    String? projectName,
    String? clientName,
    List<String>? tags,
  }) {
    return WorkPhotoRecord(
      id: id,
      imagePath: imagePath,
      capturedAtUtc: capturedAtUtc,
      latitude: latitude,
      longitude: longitude,
      placeName: placeName,
      note: note ?? this.note,
      projectName: projectName ?? this.projectName,
      clientName: clientName ?? this.clientName,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'capturedAtUtc': capturedAtUtc.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'placeName': placeName,
      'note': note,
      'projectName': projectName,
      'clientName': clientName,
      'tags': tags,
    };
  }

  factory WorkPhotoRecord.fromMap(Map<dynamic, dynamic> map) {
    return WorkPhotoRecord(
      id: map['id'] as String,
      imagePath: map['imagePath'] as String,
      capturedAtUtc: DateTime.parse(map['capturedAtUtc'] as String).toUtc(),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      placeName: map['placeName'] as String? ?? 'Unknown area',
      note: map['note'] as String?,
      projectName: map['projectName'] as String?,
      clientName: map['clientName'] as String?,
      tags: (map['tags'] as List?)?.whereType<String>().toList() ?? const [],
    );
  }
}
