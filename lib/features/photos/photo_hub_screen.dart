import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/constants/app_colors.dart';
import '../../core/i18n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/work_photo_record.dart';
import '../../widgets/app_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/work_photo_watermark.dart';
import '../settings/settings_controller.dart';
import 'photo_detail_screen.dart';
import 'photo_state.dart';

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

  /// Grid is filtered by search (state) plus the active project/client.
  List<WorkPhotoRecord> _visible() {
    final state = ref.read(photoControllerProvider);
    return state.filtered.where((item) {
      if (state.selectedProject != null && item.projectName != state.selectedProject) {
        return false;
      }
      if (state.selectedClient != null && item.clientName != state.selectedClient) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _takePhoto(bool fromCamera) async {
    final controller = ref.read(photoControllerProvider.notifier);
    final error = fromCamera
        ? await controller.captureFromCamera()
        : await controller.captureFromGallery();
    if (!mounted || error == null || error == 'Aksi dibatalkan.') return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _deleteSelected() async {
    final t = ref.read(stringsProvider);
    final selected = ref.read(photoControllerProvider).selectedItems;
    if (selected.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deletePhoto),
        content: Text('${selected.length} ${t.jobPhoto}'),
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
    if (confirmed != true) return;
    final controller = ref.read(photoControllerProvider.notifier);
    for (final item in selected) {
      await controller.deletePhoto(item.id);
    }
    controller.clearSelection();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.photoDeleted)));
    }
  }

  Future<void> _batchEdit() async {
    final t = ref.read(stringsProvider);
    var project = '';
    var client = '';
    var tags = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.batchMetadata),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: (v) => project = v,
              decoration: InputDecoration(labelText: '${t.project} (${t.optional})'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              onChanged: (v) => client = v,
              decoration: InputDecoration(labelText: '${t.client} (${t.optional})'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              onChanged: (v) => tags = v,
              decoration: InputDecoration(labelText: t.tagsCsvHint),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.apply)),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(photoControllerProvider.notifier)
          .batchUpdate(project: project, client: client, tagsCsv: tags);
    }
  }

  Future<void> _export(Future<String> Function() build) async {
    final exportService = ref.read(exportServiceProvider);
    final path = await build();
    await exportService.shareFile(path);
    await ref.read(adServiceProvider).tryShowInterstitial(AdTrigger.photoExport);
  }

  Future<void> _exportSelectedPdf() async {
    final selected = ref.read(photoControllerProvider).selectedItems;
    if (selected.isEmpty) return;
    await _export(() => ref.read(exportServiceProvider).exportPhotoPdf(records: selected));
  }

  Future<void> _exportSelectedZip() async {
    final selected = ref.read(photoControllerProvider).selectedItems;
    if (selected.isEmpty) return;
    await _export(() => ref.read(exportServiceProvider).exportPhotoZip(records: selected));
  }

  Future<void> _exportProjectReport() async {
    final selected = ref.read(photoControllerProvider).selectedItems;
    if (selected.isEmpty) return;
    final t = ref.read(stringsProvider);
    final projectName = selected.first.projectName ?? t.noProject;
    final same = selected
        .where((i) => (i.projectName ?? t.noProject) == projectName)
        .toList();
    await _export(() => ref
        .read(exportServiceProvider)
        .exportProjectReportPdf(projectName: projectName, records: same));
  }

  Future<void> _quickAdd({required bool isProject}) async {
    final t = ref.read(stringsProvider);
    var input = '';
    final value = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isProject ? t.addProjectQuick : t.addClientQuick),
        content: TextField(
          autofocus: true,
          onChanged: (v) => input = v,
          decoration: InputDecoration(
              hintText: isProject ? t.projectNameHint : t.clientNameHint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, input.trim()),
              child: Text(t.use)),
        ],
      ),
    );
    if (!mounted || value == null || value.isEmpty) return;
    final controller = ref.read(photoControllerProvider.notifier);
    if (isProject) {
      controller.selectProject(value);
    } else {
      controller.selectClient(value);
    }
  }

  void _openFilters() {
    final t = ref.read(stringsProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(photoControllerProvider);
          final controller = ref.read(photoControllerProvider.notifier);
          return Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg,
                AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.outline,
                        borderRadius: AppRadius.rPill,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _FilterGroup(
                    title: t.quickProjects,
                    children: [
                      AppChip(
                        label: t.all,
                        selected: state.selectedProject == null,
                        onTap: () => controller.selectProject(null),
                      ),
                      for (final p in state.projectSuggestions)
                        AppChip(
                          label: p,
                          selected: state.selectedProject == p,
                          onTap: () => controller.selectProject(p),
                        ),
                      AppChip(
                        label: t.add,
                        icon: Icons.add_rounded,
                        selected: false,
                        onTap: () => _quickAdd(isProject: true),
                      ),
                    ],
                  ),
                  _FilterGroup(
                    title: t.quickClients,
                    children: [
                      AppChip(
                        label: t.all,
                        selected: state.selectedClient == null,
                        onTap: () => controller.selectClient(null),
                      ),
                      for (final c in state.clientSuggestions)
                        AppChip(
                          label: c,
                          selected: state.selectedClient == c,
                          onTap: () => controller.selectClient(c),
                        ),
                      AppChip(
                        label: t.add,
                        icon: Icons.add_rounded,
                        selected: false,
                        onTap: () => _quickAdd(isProject: false),
                      ),
                    ],
                  ),
                  if (state.tagSuggestions.isNotEmpty)
                    _FilterGroup(
                      title: t.quickTags,
                      children: [
                        for (final tag in state.tagSuggestions)
                          AppChip(
                            label: tag,
                            selected: state.search.toLowerCase() == tag.toLowerCase(),
                            onTap: () => controller.setSearch(tag),
                          ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () {
                      controller.selectProject(null);
                      controller.selectClient(null);
                      controller.setSearch('');
                    },
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: Text(t.reset),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final state = ref.watch(photoControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final locale = settings.language.intlCode;
    final visible = _visible();
    final activeFilters = (state.selectedProject != null ? 1 : 0) +
        (state.selectedClient != null ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(state.selectionMode ? t.photoSelected(state.selectedIds.length) : t.jobPhoto),
        leading: state.selectionMode
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => ref.read(photoControllerProvider.notifier).clearSelection(),
              )
            : null,
        actions: state.selectionMode
            ? [
                IconButton(
                    tooltip: t.selectAll,
                    icon: const Icon(Icons.select_all_rounded),
                    onPressed: () =>
                        ref.read(photoControllerProvider.notifier).selectAllVisible()),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _batchEdit();
                      case 'pdf':
                        _exportSelectedPdf();
                      case 'zip':
                        _exportSelectedZip();
                      case 'report':
                        _exportProjectReport();
                      case 'delete':
                        _deleteSelected();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text(t.batchEdit)),
                    PopupMenuItem(value: 'pdf', child: Text(t.exportPdf)),
                    PopupMenuItem(value: 'zip', child: Text(t.exportZip)),
                    PopupMenuItem(value: 'report', child: Text(t.projectReport)),
                    PopupMenuItem(value: 'delete', child: Text(t.delete)),
                  ],
                ),
              ]
            : null,
      ),
      floatingActionButton: state.selectionMode
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton.small(
                  heroTag: 'gallery_pick',
                  onPressed: state.isBusy ? null : () => _takePhoto(false),
                  backgroundColor: theme.colorScheme.surface,
                  foregroundColor: theme.colorScheme.onSurface,
                  child: const Icon(Icons.photo_library_rounded),
                ),
                const SizedBox(height: AppSpacing.md),
                FloatingActionButton.extended(
                  heroTag: 'camera_capture',
                  onPressed: state.isBusy ? null : () => _takePhoto(true),
                  icon: state.isBusy
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.camera_alt_rounded),
                  label: Text(state.isBusy ? t.processing : t.takePhoto),
                ),
              ],
            ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.rLg,
                      color: theme.colorScheme.surface,
                      border: theme.brightness == Brightness.dark
                          ? Border.all(color: theme.colorScheme.outline)
                          : null,
                      boxShadow: AppShadows.of(context),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 38,
                          width: 38,
                          decoration: BoxDecoration(
                            color: theme.brightness == Brightness.light
                                ? AppColors.accentPale
                                : AppColors.accent.withValues(alpha: 0.20),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.verified_rounded,
                              color: AppColors.accent, size: 20),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(proofsLabel(t, state.items.length),
                              style: theme.textTheme.titleSmall),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: ref.read(photoControllerProvider.notifier).setSearch,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: t.searchPhotosHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterButton(count: activeFilters, onTap: _openFilters),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(icon: Icons.add_a_photo_rounded, message: t.noPhotos)
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 100),
                      itemCount: visible.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 0.74,
                      ),
                      itemBuilder: (context, index) => _PhotoTile(
                        item: visible[index],
                        state: state,
                        settings: settings,
                        locale: locale,
                        onTap: () {
                          if (state.selectionMode) {
                            ref
                                .read(photoControllerProvider.notifier)
                                .toggleSelection(visible[index].id);
                            return;
                          }
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) =>
                                  PhotoDetailScreen(photoId: visible[index].id)));
                        },
                        onLongPress: () => ref
                            .read(photoControllerProvider.notifier)
                            .toggleSelection(visible[index].id),
                      ),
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

  String proofsLabel(AppStrings t, int n) => t.proofsStored(n);
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = count > 0;
    return InkWell(
      borderRadius: AppRadius.rPill,
      onTap: onTap,
      child: Container(
        height: 52,
        width: 56,
        decoration: BoxDecoration(
          color: active ? theme.colorScheme.tertiary : theme.colorScheme.surface,
          borderRadius: AppRadius.rPill,
          border: theme.brightness == Brightness.dark
              ? Border.all(color: theme.colorScheme.outline)
              : null,
          boxShadow: AppShadows.of(context),
        ),
        child: Icon(Icons.tune_rounded,
            color: active
                ? theme.colorScheme.onTertiary
                : theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: children),
        ],
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.item,
    required this.state,
    required this.settings,
    required this.locale,
    required this.onTap,
    required this.onLongPress,
  });

  final WorkPhotoRecord item;
  final PhotoState state;
  final SettingsState settings;
  final String locale;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = state.selectedIds.contains(item.id);
    return InkWell(
      borderRadius: AppRadius.rMd,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: AppRadius.rMd,
          color: theme.colorScheme.surface,
          border: selected
              ? Border.all(color: AppColors.primary, width: 2)
              : theme.brightness == Brightness.dark
                  ? Border.all(color: theme.colorScheme.outline)
                  : null,
          boxShadow: AppShadows.of(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(item.imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: Colors.black26,
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image_rounded),
                      ),
                    ),
                    if (settings.watermarkEnabled)
                      Align(
                        alignment: settings.watermarkPosition == 'bottomRight'
                            ? Alignment.bottomRight
                            : Alignment.bottomLeft,
                        child: WorkPhotoWatermark(
                          record: item,
                          style: settings.watermarkStyle,
                          logoPath: settings.watermarkLogoPath,
                          opacity: settings.watermarkOpacity,
                          scale: settings.watermarkSize,
                        ),
                      ),
                    if (state.selectionMode)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            selected ? Icons.check_rounded : Icons.circle_outlined,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.projectName ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateTimeUtils.formatDateTime(item.capturedAtUtc.toLocal(), locale),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
