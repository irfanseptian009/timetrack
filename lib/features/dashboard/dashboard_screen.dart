import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/i18n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/work_photo_record.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../photos/photo_detail_screen.dart';
import '../photos/photo_hub_screen.dart';
import '../profile/profile_screen.dart';

/// Photo-first home, restyled after a premium fintech dashboard: a stacked
/// "proof card" hero, a floating quick-action dock, two promo tiles, and a
/// transaction-style recent list. The optional attendance tracker lives on
/// its own tab, never here.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _greeting(AppStrings t) {
    final hour = DateTime.now().hour;
    if (hour < 12) return t.greetingMorning;
    if (hour < 18) return t.greetingAfternoon;
    return t.greetingEvening;
  }

  Future<void> _captureFrom(
    BuildContext context,
    WidgetRef ref, {
    required bool camera,
  }) async {
    final controller = ref.read(photoControllerProvider.notifier);
    final error = camera
        ? await controller.captureFromCamera()
        : await controller.captureFromGallery();
    if (!context.mounted || error == null || error == 'Aksi dibatalkan.') {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  String _relativeLabel(
    DateTime local,
    DateTime now,
    AppStrings t,
    String locale,
  ) {
    if (DateTimeUtils.isSameDay(local, now)) return t.filterToday;
    if (DateTimeUtils.isSameDay(local, now.subtract(const Duration(days: 1)))) {
      return t.yesterday;
    }
    return DateTimeUtils.formatDate(local, locale);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final photos = ref.watch(photoControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final profile = ref.watch(profileControllerProvider);
    final locale = settings.language.intlCode;

    final now = DateTime.now();
    final items = photos.items;
    final todayCount = items
        .where((p) => DateTimeUtils.isSameDay(p.capturedAtUtc.toLocal(), now))
        .length;
    final weekStart = DateTimeUtils.startOfWeek(now);
    final weekEnd = weekStart.add(const Duration(days: 7));
    final weekCount = items.where((p) {
      final local = p.capturedAtUtc.toLocal();
      return !local.isBefore(weekStart) && local.isBefore(weekEnd);
    }).length;

    final projectCounts = <String, int>{};
    for (final p in items) {
      final name = p.projectName;
      if (name == null || name.isEmpty) continue;
      projectCounts[name] = (projectCounts[name] ?? 0) + 1;
    }
    final topProjects = projectCounts.keys.toList()
      ..sort((a, b) => projectCounts[b]!.compareTo(projectCounts[a]!));

    final recent = [...items]
      ..sort((a, b) => b.capturedAtUtc.compareTo(a.capturedAtUtc));
    final recentItems = recent.take(6).toList();

    final firstName = profile.name.isEmpty ? '' : profile.name.split(' ').first;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          children: [
            Row(
              children: [
                _Avatar(
                  initials: profile.initials,
                  photoPath: profile.photoPath,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        firstName.isEmpty
                            ? _greeting(t)
                            : '${_greeting(t)}, $firstName',
                        style: theme.textTheme.headlineSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateTimeUtils.formatLongDate(now, locale),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                _RoundIconButton(
                  icon: Icons.search_rounded,
                  tooltip: t.search,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PhotoHubScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _ProofStack(
              items: recentItems,
              locale: locale,
              firstPhotoLabel: t.firstPhotoPrompt,
              verifiedLabel: t.verifiedBadge,
              onTapFront: recentItems.isEmpty
                  ? () => _captureFrom(context, ref, camera: true)
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PhotoDetailScreen(photoId: recentItems.first.id),
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _QuickActionsDock(
              busy: photos.isBusy,
              allLabel: t.browseAllPhotos,
              projectLabel: t.projectsLabel,
              captureLabel: t.takePhoto,
              galleryLabel: t.takeFromGallery,
              onAll: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const PhotoHubScreen())),
              onProjects: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const PhotoHubScreen())),
              onCapture: () => _captureFrom(context, ref, camera: true),
              onGallery: () => _captureFrom(context, ref, camera: false),
            ),
            const SizedBox(height: AppSpacing.lg),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _QuickStatusTile(
                      icon: Icons.branding_watermark_rounded,
                      value: settings.watermarkEnabled
                          ? t.watermarkOn
                          : t.watermarkOff,
                      label: t.watermark,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: _QuickProjectsCard(
                      title: t.quickProjects,
                      countLabel: t.quickProjectsCount(topProjects.length),
                      projectNames: topProjects.take(3).toList(),
                      overflow: topProjects.length > 3
                          ? topProjects.length - 3
                          : 0,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PhotoHubScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: t.photosToday,
                    value: '$todayCount',
                    icon: Icons.today_rounded,
                    accent: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatCard(
                    label: t.photosWeek,
                    value: '$weekCount',
                    icon: Icons.calendar_view_week_rounded,
                    accent: AppColors.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatCard(
                    label: t.projectsLabel,
                    value: '${topProjects.length}',
                    icon: Icons.folder_rounded,
                    accent: AppColors.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: t.recentPhotos,
              trailing: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PhotoHubScreen()),
                ),
                child: Text(t.seeAll),
              ),
            ),
            if (recentItems.isEmpty)
              GlassCard(
                child: Row(
                  children: [
                    Icon(
                      Icons.add_a_photo_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        t.noPhotos,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              )
            else
              _TransactionList(
                items: recentItems,
                locale: locale,
                relativeLabel: (local) => _relativeLabel(local, now, t, locale),
                onTap: (item) => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PhotoDetailScreen(photoId: item.id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The "wallet" of proof photos: two decorative gradient cards peeking
/// behind the most recent photo (or a capture prompt when empty).
class _ProofStack extends StatelessWidget {
  const _ProofStack({
    required this.items,
    required this.locale,
    required this.firstPhotoLabel,
    required this.verifiedLabel,
    required this.onTapFront,
  });

  final List<WorkPhotoRecord> items;
  final String locale;
  final String firstPhotoLabel;
  final String verifiedLabel;
  final VoidCallback onTapFront;

  @override
  Widget build(BuildContext context) {
    const frontHeight = 188.0;
    const peek = 40.0;

    return SizedBox(
      height: frontHeight + peek,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 34,
            right: 34,
            child: Transform.rotate(
              angle: -0.09,
              child: _GhostCard(
                height: 148,
                gradient: AppColors.accentGradient,
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Transform.rotate(
              angle: 0.05,
              child: _GhostCard(height: 162, gradient: AppColors.brandGradient),
            ),
          ),
          Positioned(
            top: peek,
            left: 0,
            right: 0,
            child: _FrontCard(
              height: frontHeight,
              item: items.isNotEmpty ? items.first : null,
              locale: locale,
              firstPhotoLabel: firstPhotoLabel,
              verifiedLabel: verifiedLabel,
              onTap: onTapFront,
            ),
          ),
        ],
      ),
    );
  }
}

class _GhostCard extends StatelessWidget {
  const _GhostCard({required this.height, required this.gradient});
  final double height;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: AppRadius.rXl,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [for (final c in gradient) c.withValues(alpha: 0.55)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
    );
  }
}

class _FrontCard extends StatelessWidget {
  const _FrontCard({
    required this.height,
    required this.item,
    required this.locale,
    required this.firstPhotoLabel,
    required this.verifiedLabel,
    required this.onTap,
  });

  final double height;
  final WorkPhotoRecord? item;
  final String locale;
  final String firstPhotoLabel;
  final String verifiedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadius.rXl,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: item == null
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppColors.nebulaGradient,
                  )
                : null,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (item != null)
                Image.file(
                  File(item!.imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const ColoredBox(color: Colors.black38),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(
                        alpha: item == null ? 0.05 : 0.55,
                      ),
                      Colors.transparent,
                      Colors.black.withValues(
                        alpha: item == null ? 0.15 : 0.65,
                      ),
                    ],
                  ),
                ),
              ),
              if (item == null)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 56,
                        width: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.add_a_photo_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        firstPhotoLabel,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.md,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.20),
                      borderRadius: AppRadius.rPill,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          verifiedLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item!.projectName ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${item!.placeName} • ${DateTimeUtils.formatTime(item!.capturedAtUtc.toLocal(), locale)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating dock of quick actions: browse / project filter / capture /
/// gallery pick — mirrors a fintech app's Request/Transfer/+ row.
class _QuickActionsDock extends StatelessWidget {
  const _QuickActionsDock({
    required this.busy,
    required this.allLabel,
    required this.projectLabel,
    required this.captureLabel,
    required this.galleryLabel,
    required this.onAll,
    required this.onProjects,
    required this.onCapture,
    required this.onGallery,
  });

  final bool busy;
  final String allLabel;
  final String projectLabel;
  final String captureLabel;
  final String galleryLabel;
  final VoidCallback onAll;
  final VoidCallback onProjects;
  final VoidCallback onCapture;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rXl,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Row(
        children: [
          _ActionCircle(
            icon: Icons.grid_view_rounded,
            label: allLabel,
            onTap: onAll,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _ActionPill(
              icon: Icons.folder_outlined,
              label: projectLabel,
              onTap: onProjects,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _ActionPill(
              icon: Icons.photo_camera_rounded,
              label: captureLabel,
              onTap: busy ? null : onCapture,
              emphasized: true,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ActionCircle(
            icon: Icons.photo_library_outlined,
            label: galleryLabel,
            onTap: busy ? null : onGallery,
          ),
        ],
      ),
    );
  }
}

class _ActionCircle extends StatelessWidget {
  const _ActionCircle({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neutralBg = theme.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.06)
        : theme.colorScheme.surfaceContainerHighest;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: neutralBg,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              height: 46,
              width: 46,
              child: Icon(
                icon,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(fontSize: 10.5),
        ),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neutralBg = theme.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.06)
        : theme.colorScheme.surfaceContainerHighest;
    return Material(
      color: emphasized ? Colors.transparent : neutralBg,
      borderRadius: AppRadius.rPill,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: AppRadius.rPill,
          gradient: emphasized
              ? const LinearGradient(colors: AppColors.brandGradient)
              : null,
          boxShadow: emphasized
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                    spreadRadius: -4,
                  ),
                ]
              : null,
        ),
        child: InkWell(
          borderRadius: AppRadius.rPill,
          onTap: onTap,
          child: SizedBox(
            height: 46,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: emphasized
                      ? Colors.white
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: emphasized
                          ? Colors.white
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickStatusTile extends StatelessWidget {
  const _QuickStatusTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.rLg,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: AppRadius.rLg,
            border: isLight
                ? null
                : Border.all(color: theme.colorScheme.outline),
            boxShadow: AppShadows.of(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.accentGradient,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickProjectsCard extends StatelessWidget {
  const _QuickProjectsCard({
    required this.title,
    required this.countLabel,
    required this.projectNames,
    required this.overflow,
    required this.onTap,
  });

  final String title;
  final String countLabel;
  final List<String> projectNames;
  final int overflow;
  final VoidCallback onTap;

  static const _palette = [
    AppColors.primary,
    AppColors.accent,
    AppColors.info,
    AppColors.warning,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.rLg,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: AppRadius.rLg,
            border: isLight
                ? null
                : Border.all(color: theme.colorScheme.outline),
            boxShadow: AppShadows.of(context),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      countLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                height: 34,
                width: projectNames.isEmpty
                    ? 34
                    : 34 +
                          (projectNames.length - 1) * 18 +
                          (overflow > 0 ? 18 : 0),
                child: Stack(
                  children: [
                    if (projectNames.isEmpty)
                      Positioned(
                        left: 0,
                        child: _AvatarDot(
                          color: theme.colorScheme.outline,
                          label: '+',
                        ),
                      )
                    else ...[
                      for (var i = 0; i < projectNames.length; i++)
                        Positioned(
                          left: i * 18.0,
                          child: _AvatarDot(
                            color: _palette[i % _palette.length],
                            label: projectNames[i].isNotEmpty
                                ? projectNames[i].substring(0, 1).toUpperCase()
                                : '?',
                          ),
                        ),
                      if (overflow > 0)
                        Positioned(
                          left: projectNames.length * 18.0,
                          child: _AvatarDot(
                            color: theme.colorScheme.outline,
                            label: '+$overflow',
                            small: true,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarDot extends StatelessWidget {
  const _AvatarDot({
    required this.color,
    required this.label,
    this.small = false,
  });
  final Color color;
  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      width: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.surface,
          width: 2,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: small ? 9.5 : 12.5,
        ),
      ),
    );
  }
}

/// A flat, transaction-list-style row group for the most recent proofs.
class _TransactionList extends StatelessWidget {
  const _TransactionList({
    required this.items,
    required this.locale,
    required this.relativeLabel,
    required this.onTap,
  });

  final List<WorkPhotoRecord> items;
  final String locale;
  final String Function(DateTime local) relativeLabel;
  final void Function(WorkPhotoRecord item) onTap;

  static const _palette = [
    AppColors.primary,
    AppColors.accent,
    AppColors.info,
    AppColors.warning,
    AppColors.primarySoft,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rLg,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(height: 1, indent: 70, color: theme.dividerColor),
            _TransactionRow(
              item: items[i],
              locale: locale,
              relative: relativeLabel(items[i].capturedAtUtc.toLocal()),
              color: _palette[i % _palette.length],
              onTap: () => onTap(items[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.item,
    required this.locale,
    required this.relative,
    required this.color,
    required this.onTap,
  });

  final WorkPhotoRecord item;
  final String locale;
  final String relative;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = File(item.imagePath);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: SizedBox(
                height: 46,
                width: 46,
                child: file.existsSync()
                    ? Image.file(file, fit: BoxFit.cover)
                    : Container(
                        color: color.withValues(alpha: 0.22),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.image_rounded,
                          color: color,
                          size: 20,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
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
                    '$relative • ${item.placeName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateTimeUtils.formatTime(
                    item.capturedAtUtc.toLocal(),
                    locale,
                  ),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: theme.colorScheme.surface,
        shape: CircleBorder(
          side: isLight
              ? BorderSide.none
              : BorderSide(color: theme.colorScheme.outline),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            width: 44,
            child: Icon(icon, size: 20, color: theme.colorScheme.onSurface),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.initials,
    required this.photoPath,
    required this.onTap,
  });
  final String initials;
  final String? photoPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        height: 46,
        width: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: AppColors.brandGradient),
          image: photoPath != null
              ? DecorationImage(
                  image: FileImage(File(photoPath!)),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        alignment: Alignment.center,
        child: photoPath == null
            ? Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              )
            : null,
      ),
    );
  }
}
