import '../../core/services/storage_service.dart';
import '../models/work_photo_record.dart';

class LocalWorkPhotoDataSource {
  LocalWorkPhotoDataSource(this._storageService);

  final StorageService _storageService;

  Future<void> save(WorkPhotoRecord record) async {
    await _storageService.workPhotosBox.put(record.id, record.toMap());
  }

  Future<void> delete(String id) async {
    await _storageService.workPhotosBox.delete(id);
  }

  List<WorkPhotoRecord> getAll() {
    final items = _storageService.workPhotosBox.values
        .whereType<Map>()
        .map(WorkPhotoRecord.fromMap)
        .toList();
    items.sort((a, b) => b.capturedAtUtc.compareTo(a.capturedAtUtc));
    return items;
  }
}
