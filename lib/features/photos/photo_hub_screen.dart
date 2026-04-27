import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/date_time_utils.dart';
import '../../widgets/work_photo_watermark.dart';
import 'photo_detail_screen.dart';

class PhotoHubScreen extends ConsumerStatefulWidget {
  const PhotoHubScreen({super.key});

  @override
  ConsumerState<PhotoHubScreen> createState() => _PhotoHubScreenState();
}

class _PhotoHubScreenState extends ConsumerState<PhotoHubScreen> {
  BannerAd? _bannerAd;
  bool _bannerReady = false;

  @override
  void initState() {
    super.initState();
    _bannerAd = ref.read(adServiceProvider).createDashboardBanner(
      onLoaded: () {
        if (mounted) setState(() => _bannerReady = true);
      },
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _takePhoto(bool fromCamera) async {
    final controller = ref.read(photoControllerProvider.notifier);
    final error = fromCamera
        ? await controller.captureFromCamera()
        : await controller.captureFromGallery();

    if (!mounted || error == null || error == 'Aksi dibatalkan.') return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _addQuickProject() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Proyek Cepat'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nama proyek'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Pakai'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || value == null || value.isEmpty) return;
    ref.read(photoControllerProvider.notifier).selectProject(value);
  }

  Future<void> _addQuickClient() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Klien Cepat'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nama klien'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Pakai'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || value == null || value.isEmpty) return;
    ref.read(photoControllerProvider.notifier).selectClient(value);
  }

  @override
  Widget build(BuildContext context) {
    final photoState = ref.watch(photoControllerProvider);
    final settings = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Job Photo')),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'gallery_pick',
            onPressed: photoState.isBusy ? null : () => _takePhoto(false),
            backgroundColor: Colors.white,
            icon: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
            label: const Text('Galeri', style: TextStyle(color: AppColors.primary)),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'camera_capture',
            onPressed: photoState.isBusy ? null : () => _takePhoto(true),
            backgroundColor: AppColors.primary,
            icon: photoState.isBusy
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.camera_alt_rounded),
            label: Text(photoState.isBusy ? 'Memproses...' : 'Ambil Foto'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_rounded, color: Colors.white),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${photoState.items.length} bukti kerja tersimpan offline',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: ref.read(photoControllerProvider.notifier).setSearch,
                    decoration: const InputDecoration(
                      hintText: 'Cari catatan, proyek, klien, lokasi, tag...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Proyek cepat',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: photoState.selectedProject == null,
                          onSelected: (_) {
                            ref.read(photoControllerProvider.notifier).selectProject(null);
                          },
                        ),
                        const SizedBox(width: 8),
                        ...photoState.projectSuggestions.map(
                          (project) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(project),
                              selected: photoState.selectedProject == project,
                              onSelected: (_) {
                                ref.read(photoControllerProvider.notifier).selectProject(project);
                              },
                            ),
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Tambah'),
                          onPressed: _addQuickProject,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Klien cepat',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: photoState.selectedClient == null,
                          onSelected: (_) {
                            ref.read(photoControllerProvider.notifier).selectClient(null);
                          },
                        ),
                        const SizedBox(width: 8),
                        ...photoState.clientSuggestions.map(
                          (client) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(client),
                              selected: photoState.selectedClient == client,
                              onSelected: (_) {
                                ref.read(photoControllerProvider.notifier).selectClient(client);
                              },
                            ),
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Tambah'),
                          onPressed: _addQuickClient,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: photoState.filtered.isEmpty
                  ? const Center(
                      child: Text('Belum ada foto pekerjaan. Mulai dari tombol Ambil Foto.'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 100),
                      itemCount: photoState.filtered.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.78,
                      ),
                      itemBuilder: (context, index) {
                        final item = photoState.filtered[index];
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PhotoDetailScreen(photoId: item.id),
                              ),
                            );
                          },
                          child: Ink(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: Theme.of(context).cardColor,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(14),
                                    ),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.file(
                                          File(item.imagePath),
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            color: Colors.black12,
                                            alignment: Alignment.center,
                                            child: const Icon(Icons.broken_image_rounded),
                                          ),
                                        ),
                                        if (settings.watermarkEnabled)
                                          Align(
                                            alignment: Alignment.bottomLeft,
                                            child: WorkPhotoWatermark(
                                              record: item,
                                              style: settings.watermarkStyle,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (item.clientName != null)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                                    child: Text(
                                      item.clientName!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.projectName ?? 'Tanpa proyek',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        DateTimeUtils.formatDateTime(
                                          item.capturedAtUtc.toLocal(),
                                        ),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (_bannerReady && _bannerAd != null)
              SizedBox(
                height: _bannerAd!.size.height.toDouble(),
                width: _bannerAd!.size.width.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
          ],
        ),
      ),
    );
  }
}
