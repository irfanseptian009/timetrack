import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/work_photo_record.dart';
import '../../widgets/work_photo_watermark.dart';

class PhotoDetailScreen extends ConsumerStatefulWidget {
  const PhotoDetailScreen({super.key, required this.photoId});

  final String photoId;

  @override
  ConsumerState<PhotoDetailScreen> createState() => _PhotoDetailScreenState();
}

class _PhotoDetailScreenState extends ConsumerState<PhotoDetailScreen> {
  late final TextEditingController _noteController;
  late final TextEditingController _projectController;
  late final TextEditingController _clientController;
  late final TextEditingController _tagsController;

  @override
  void initState() {
    super.initState();
    final photo = _findPhoto();
    _noteController = TextEditingController(text: photo?.note ?? '');
    _projectController = TextEditingController(text: photo?.projectName ?? '');
    _clientController = TextEditingController(text: photo?.clientName ?? '');
    _tagsController = TextEditingController(text: (photo?.tags ?? const []).join(', '));
  }

  @override
  void dispose() {
    _noteController.dispose();
    _projectController.dispose();
    _clientController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  WorkPhotoRecord? _findPhoto() {
    final state = ref.read(photoControllerProvider);
    for (final item in state.items) {
      if (item.id == widget.photoId) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final currentState = ref.watch(photoControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    WorkPhotoRecord? photo;
    for (final item in currentState.items) {
      if (item.id == widget.photoId) {
        photo = item;
        break;
      }
    }

    photo ??= _findPhoto();

    final selectedPhoto = photo;
    if (selectedPhoto == null) {
      return const Scaffold(body: Center(child: Text('Foto tidak ditemukan.')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Bukti Kerja')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 260,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(selectedPhoto.imagePath),
                    fit: BoxFit.cover,
                  ),
                  if (settings.watermarkEnabled)
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: WorkPhotoWatermark(
                        record: selectedPhoto,
                        style: settings.watermarkStyle,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('Waktu: ${DateTimeUtils.formatDateTime(selectedPhoto.capturedAtUtc.toLocal())}'),
          Text('Lokasi: ${selectedPhoto.placeName}'),
          Text('Koordinat: ${selectedPhoto.latitude}, ${selectedPhoto.longitude}'),
          const SizedBox(height: 14),
          TextField(
            controller: _projectController,
            decoration: const InputDecoration(labelText: 'Proyek'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _clientController,
            decoration: const InputDecoration(labelText: 'Klien'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _tagsController,
            decoration: const InputDecoration(labelText: 'Tag (pisahkan koma)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Catatan pekerjaan'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              await ref.read(photoControllerProvider.notifier).updateMetadata(
                item: selectedPhoto,
                note: _noteController.text,
                project: _projectController.text,
                client: _clientController.text,
                tagsCsv: _tagsController.text,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Metadata berhasil disimpan.')),
                );
              }
            },
            icon: const Icon(Icons.save_rounded),
            label: const Text('Simpan Metadata'),
          ),
        ],
      ),
    );
  }
}
