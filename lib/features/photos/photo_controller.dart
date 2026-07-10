import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/providers/app_providers.dart';
import '../../data/models/work_photo_record.dart';
import 'photo_state.dart';

class PhotoController extends StateNotifier<PhotoState> {
  PhotoController(this.ref) : super(PhotoState.initial()) {
    reload();
  }

  final Ref ref;
  final _picker = ImagePicker();
  final _uuid = const Uuid();

  void reload() {
    final items = ref.read(workPhotoRepositoryProvider).getAll();
    state = state.copyWith(items: items, error: null);
  }

  void setSearch(String value) {
    state = state.copyWith(search: value);
  }

  void selectProject(String? value) {
    state = PhotoState(
      items: state.items,
      isBusy: state.isBusy,
      search: state.search,
      selectedProject: value,
      selectedClient: state.selectedClient,
      selectionMode: state.selectionMode,
      selectedIds: state.selectedIds,
      error: null,
    );
  }

  void selectClient(String? value) {
    state = PhotoState(
      items: state.items,
      isBusy: state.isBusy,
      search: state.search,
      selectedProject: state.selectedProject,
      selectedClient: value,
      selectionMode: state.selectionMode,
      selectedIds: state.selectedIds,
      error: null,
    );
  }

  void setSelectionMode(bool enabled) {
    state = state.copyWith(
      selectionMode: enabled,
      selectedIds: enabled ? state.selectedIds : <String>{},
    );
  }

  void toggleSelection(String id) {
    final next = Set<String>.from(state.selectedIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(selectionMode: true, selectedIds: next);
  }

  void clearSelection() {
    state = state.copyWith(selectionMode: false, selectedIds: <String>{});
  }

  void selectAllVisible() {
    final ids = state.filtered.map((item) => item.id).toSet();
    state = state.copyWith(selectionMode: true, selectedIds: ids);
  }

  Future<String?> captureFromCamera() => _capture(ImageSource.camera);

  Future<String?> captureFromGallery() => _capture(ImageSource.gallery);

  Future<String?> _capture(ImageSource source) async {
    state = state.copyWith(isBusy: true, error: null);
    try {
      final xFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (xFile == null) {
        state = state.copyWith(isBusy: false);
        return 'Aksi dibatalkan.';
      }

      final location = await ref.read(locationServiceProvider).getCurrentSnapshot();
      final record = WorkPhotoRecord(
        id: _uuid.v4(),
        imagePath: xFile.path,
        capturedAtUtc: DateTime.now().toUtc(),
        latitude: location.latitude,
        longitude: location.longitude,
        placeName: location.placeName,
        projectName: state.selectedProject,
        clientName: state.selectedClient,
      );

      await ref.read(workPhotoRepositoryProvider).save(record);
      reload();
      return null;
    } catch (error) {
      final message = error.toString();
      state = state.copyWith(error: message);
      return message;
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }

  Future<void> deletePhoto(String id) async {
    await ref.read(workPhotoRepositoryProvider).delete(id);
    final next = Set<String>.from(state.selectedIds)..remove(id);
    state = state.copyWith(selectedIds: next);
    reload();
  }

  Future<void> updateMetadata({
    required WorkPhotoRecord item,
    required String note,
    required String project,
    required String client,
    required String tagsCsv,
  }) async {
    final updated = item.copyWith(
      note: note.trim().isEmpty ? null : note.trim(),
      projectName: project.trim().isEmpty ? null : project.trim(),
      clientName: client.trim().isEmpty ? null : client.trim(),
      tags: tagsCsv
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );

    await ref.read(workPhotoRepositoryProvider).save(updated);
    reload();
  }

  Future<void> batchUpdate({
    required String project,
    required String client,
    required String tagsCsv,
  }) async {
    final updates = state.selectedItems;
    for (final item in updates) {
      final updated = item.copyWith(
        projectName: project.trim().isEmpty ? item.projectName : project.trim(),
        clientName: client.trim().isEmpty ? item.clientName : client.trim(),
        tags: tagsCsv.trim().isEmpty
            ? item.tags
            : tagsCsv
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList(),
      );
      await ref.read(workPhotoRepositoryProvider).save(updated);
    }
    reload();
    clearSelection();
  }
}
