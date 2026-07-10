import '../datasources/local_work_photo_datasource.dart';
import '../models/work_photo_record.dart';

class WorkPhotoRepository {
  WorkPhotoRepository(this._local);

  final LocalWorkPhotoDataSource _local;

  Future<void> save(WorkPhotoRecord record) => _local.save(record);

  Future<void> delete(String id) => _local.delete(id);

  List<WorkPhotoRecord> getAll() => _local.getAll();
}
