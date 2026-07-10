import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/models/work_photo_record.dart';
import '../services/storage_service.dart';

class BackupService {
  BackupService(this._storageService);

  final StorageService _storageService;

  Future<String> exportJobPhotoBackup() async {
    final archive = Archive();
    final items = _storageService.workPhotosBox.values
        .whereType<Map>()
        .map(WorkPhotoRecord.fromMap)
        .toList();

    final metadata = jsonEncode(items.map((item) => item.toMap()).toList());
    archive.addFile(ArchiveFile('metadata.json', metadata.length, metadata.codeUnits));

    for (final item in items) {
      final file = File(item.imagePath);
      if (!file.existsSync()) continue;
      final bytes = await file.readAsBytes();
      final filename = item.imagePath.split('/').last;
      archive.addFile(ArchiveFile('images/$filename', bytes.length, bytes));
    }

    final zipData = ZipEncoder().encode(archive);
    final directory = await getTemporaryDirectory();
    final filename = 'timetrack_backup_${DateTime.now().millisecondsSinceEpoch}.zip';
    final zipFile = File('${directory.path}/$filename');
    await zipFile.writeAsBytes(zipData, flush: true);
    return zipFile.path;
  }

  Future<int> restoreJobPhotoBackup(String zipPath) async {
    final file = File(zipPath);
    if (!file.existsSync()) return 0;
    final bytes = await file.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final metadataFile = archive.files.firstWhere(
      (f) => f.name == 'metadata.json',
      orElse: () => ArchiveFile('metadata.json', 0, []),
    );

    if (metadataFile.content.isEmpty) return 0;

    final decoded = utf8.decode(metadataFile.content as List<int>);
    final List<dynamic> rawList = jsonDecode(decoded) as List<dynamic>;

    final docsDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${docsDir.path}/job_photos');
    if (!imagesDir.existsSync()) imagesDir.createSync(recursive: true);

    var restored = 0;
    for (final item in rawList.whereType<Map>()) {
      final record = WorkPhotoRecord.fromMap(item);
      final originalName = record.imagePath.split('/').last;
      final entry = archive.files.firstWhere(
        (f) => f.name == 'images/$originalName',
        orElse: () => ArchiveFile('', 0, []),
      );

      if (entry.content.isEmpty) continue;

      final newPath = '${imagesDir.path}/${record.id}_$originalName';
      final imageFile = File(newPath);
      await imageFile.writeAsBytes(entry.content as List<int>, flush: true);

      final updated = record.copyWith();
      final saved = WorkPhotoRecord(
        id: updated.id,
        imagePath: newPath,
        capturedAtUtc: updated.capturedAtUtc,
        latitude: updated.latitude,
        longitude: updated.longitude,
        placeName: updated.placeName,
        note: updated.note,
        projectName: updated.projectName,
        clientName: updated.clientName,
        tags: updated.tags,
      );

      await _storageService.workPhotosBox.put(saved.id, saved.toMap());
      restored += 1;
    }

    return restored;
  }
}
