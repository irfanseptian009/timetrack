import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/work_photo_record.dart';
import '../../widgets/primary_button.dart';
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
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final photo = _findPhoto();
    _noteController = TextEditingController(text: photo?.note ?? '');
    _projectController = TextEditingController(text: photo?.projectName ?? '');
    _clientController = TextEditingController(text: photo?.clientName ?? '');
    _tagsController =
        TextEditingController(text: (photo?.tags ?? const []).join(', '));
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

  Future<void> _save(WorkPhotoRecord photo) async {
    final t = ref.read(stringsProvider);
    setState(() => _saving = true);
    await ref.read(photoControllerProvider.notifier).updateMetadata(
          item: photo,
          note: _noteController.text,
          project: _projectController.text,
          client: _clientController.text,
          tagsCsv: _tagsController.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.metadataSaved)));
  }

  Future<void> _delete() async {
    final t = ref.read(stringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deletePhoto),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(photoControllerProvider.notifier).deletePhoto(widget.photoId);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.photoDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final state = ref.watch(photoControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final locale = settings.language.intlCode;

    WorkPhotoRecord? photo;
    for (final item in state.items) {
      if (item.id == widget.photoId) {
        photo = item;
        break;
      }
    }
    if (photo == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(t.photoNotFound)),
      );
    }
    final selectedPhoto = photo;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.proofDetail),
        actions: [
          IconButton(
            tooltip: t.delete,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          ClipRRect(
            borderRadius: AppRadius.rLg,
            child: SizedBox(
              height: 280,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(selectedPhoto.imagePath), fit: BoxFit.cover),
                  if (settings.watermarkEnabled)
                    Align(
                      alignment: settings.watermarkPosition == 'bottomRight'
                          ? Alignment.bottomRight
                          : Alignment.bottomLeft,
                      child: WorkPhotoWatermark(
                        record: selectedPhoto,
                        style: settings.watermarkStyle,
                        logoPath: settings.watermarkLogoPath,
                        opacity: settings.watermarkOpacity,
                        scale: settings.watermarkSize,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _InfoRow(
            icon: Icons.schedule_rounded,
            label: t.time,
            value: DateTimeUtils.formatDateTime(
                selectedPhoto.capturedAtUtc.toLocal(), locale),
          ),
          _InfoRow(
            icon: Icons.place_outlined,
            label: t.location,
            value: selectedPhoto.placeName,
          ),
          _InfoRow(
            icon: Icons.my_location_rounded,
            label: t.coordinates,
            value:
                '${selectedPhoto.latitude.toStringAsFixed(5)}, ${selectedPhoto.longitude.toStringAsFixed(5)}',
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _projectController,
            decoration: InputDecoration(
                labelText: t.project, prefixIcon: const Icon(Icons.work_outline_rounded)),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _clientController,
            decoration: InputDecoration(
                labelText: t.client,
                prefixIcon: const Icon(Icons.badge_outlined)),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _tagsController,
            decoration: InputDecoration(
                labelText: t.tagsCsvHint,
                prefixIcon: const Icon(Icons.sell_outlined)),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _noteController,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: t.workNote,
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: t.saveMetadata,
            icon: Icons.save_rounded,
            busy: _saving,
            onPressed: () => _save(selectedPhoto),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('ID: ${selectedPhoto.id}',
              style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.md),
          Text('$label: ', style: theme.textTheme.bodyMedium),
          Expanded(
            child: Text(value,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
