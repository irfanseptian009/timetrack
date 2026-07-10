import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_links.dart';
import '../../core/i18n/app_locale.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/ad_service.dart';
import '../../core/services/seed_data_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/section_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final settingsCtrl = ref.read(settingsControllerProvider.notifier);
    final profile = ref.watch(profileControllerProvider);
    final photos = ref.watch(photoControllerProvider);
    final attendance = ref.watch(attendanceControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.navProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editProfile(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxxl),
        children: [
          // Profile header — a member "e-card" on the sunset gradient.
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              borderRadius: AppRadius.rXl,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.sunsetGradient,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.sunsetGradient.last.withValues(alpha: 0.35),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                  spreadRadius: -10,
                ),
              ],
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _pickAvatar(ref),
                  child: Stack(
                    children: [
                      Container(
                        height: 66,
                        width: 66,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.25),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                              width: 2),
                          image: profile.photoPath != null
                              ? DecorationImage(
                                  image: FileImage(File(profile.photoPath!)),
                                  fit: BoxFit.cover)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: profile.photoPath == null
                            ? Text(profile.initials,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800))
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              size: 13, color: AppColors.ink),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name.isEmpty ? t.guest : profile.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        profile.role.isEmpty ? t.fieldWorker : profile.role,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (profile.email != null && profile.email!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          profile.email!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _InfoCard(
            icon: Icons.offline_bolt_rounded,
            title: t.offlineMode,
            subtitle: t.offlineSub(photos.items.length, attendance.records.length),
          ),

          // ---- Preferences ----
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(title: t.preferences),
          _SettingsCard(children: [
            ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: Text(t.language),
              trailing: SegmentedButton<AppLang>(
                segments: [
                  for (final lang in AppLang.values)
                    ButtonSegment(value: lang, label: Text(lang.shortLabel)),
                ],
                selected: {settings.language},
                showSelectedIcon: false,
                onSelectionChanged: (s) => settingsCtrl.setLanguage(s.first),
              ),
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_rounded),
              value: settings.darkMode,
              onChanged: settingsCtrl.toggleDarkMode,
              title: Text(t.darkMode),
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.punch_clock_outlined),
              value: settings.attendanceEnabled,
              onChanged: settingsCtrl.setAttendanceEnabled,
              title: Text(t.attendanceModeLabel),
              subtitle: Text(t.attendanceModeSub),
            ),
            // Attendance-only preferences stay hidden in photo-only mode.
            if (settings.attendanceEnabled) ...[
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.flag_rounded),
                title: Text(t.dailyTarget),
                subtitle: Slider(
                  value: settings.dailyTargetHours,
                  min: 1,
                  max: 16,
                  divisions: 15,
                  label: '${settings.dailyTargetHours.toStringAsFixed(0)} ${t.hoursWord}',
                  onChanged: settingsCtrl.setDailyTarget,
                ),
                trailing: Text('${settings.dailyTargetHours.toStringAsFixed(0)} ${t.hoursShort}',
                    style: theme.textTheme.titleSmall),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active_rounded),
                value: settings.remindersEnabled,
                onChanged: settingsCtrl.toggleReminders,
                title: Text(t.reminders),
                subtitle: Text(t.remindersSub),
              ),
            ],
          ]),

          // ---- Office location (attendance mode only) ----
          if (settings.attendanceEnabled) ...[
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: t.officeLocation),
            _SettingsCard(children: [
              ListTile(
                leading: const Icon(Icons.business_rounded),
                title: Text(settings.hasOffice
                    ? (settings.officeName ?? t.officeLocation)
                    : t.officeNotSet),
                subtitle: settings.hasOffice
                    ? Text(
                        '${settings.officeLat!.toStringAsFixed(4)}, ${settings.officeLng!.toStringAsFixed(4)}')
                    : null,
                trailing: TextButton.icon(
                  onPressed: () => _setOffice(context, ref),
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(t.setOfficeHere),
                ),
              ),
              if (settings.hasOffice) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.adjust_rounded),
                  title: Text(t.officeRadius),
                  subtitle: Slider(
                    value: settings.officeRadius,
                    min: 50,
                    max: 1000,
                    divisions: 19,
                    label: '${settings.officeRadius.toStringAsFixed(0)} m',
                    onChanged: settingsCtrl.setOfficeRadius,
                  ),
                  trailing: Text('${settings.officeRadius.toStringAsFixed(0)} m',
                      style: theme.textTheme.titleSmall),
                ),
              ],
            ]),
          ],

          // ---- Watermark ----
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(title: t.watermark),
          _SettingsCard(children: [
            SwitchListTile(
              secondary: const Icon(Icons.branding_watermark_rounded),
              value: settings.watermarkEnabled,
              onChanged: settingsCtrl.toggleWatermark,
              title: Text(t.watermark),
              subtitle: Text(t.watermarkSub),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.layers_rounded),
              title: Text(t.watermarkStyle),
              trailing: DropdownButton<String>(
                value: settings.watermarkStyle,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'classic', child: Text('classic')),
                  DropdownMenuItem(value: 'compact', child: Text('compact')),
                ],
                onChanged: (v) => v == null ? null : settingsCtrl.updateWatermarkStyle(v),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.image_rounded),
              title: Text(t.watermarkLogo),
              subtitle: Text(settings.watermarkLogoPath == null
                  ? t.none
                  : settings.watermarkLogoPath!.split('/').last),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: t.removeLogo,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: settings.watermarkLogoPath == null
                        ? null
                        : () => settingsCtrl.updateWatermarkLogoPath(null),
                  ),
                  IconButton(
                    tooltip: t.pickLogo,
                    icon: const Icon(Icons.upload_rounded),
                    onPressed: () async {
                      final result = await FilePicker.platform
                          .pickFiles(type: FileType.image, allowMultiple: false);
                      final path = result?.files.single.path;
                      if (path != null) await settingsCtrl.updateWatermarkLogoPath(path);
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.open_with_rounded),
              title: Text(t.watermarkPosition),
              trailing: DropdownButton<String>(
                value: settings.watermarkPosition,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'bottomLeft', child: Text('bottomLeft')),
                  DropdownMenuItem(value: 'bottomRight', child: Text('bottomRight')),
                ],
                onChanged: (v) => v == null ? null : settingsCtrl.updateWatermarkPosition(v),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.opacity_rounded),
              title: Text(t.watermarkOpacity),
              subtitle: Slider(
                value: settings.watermarkOpacity,
                min: 0.2,
                max: 1.0,
                divisions: 8,
                onChanged: settingsCtrl.updateWatermarkOpacity,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.zoom_out_map_rounded),
              title: Text(t.watermarkSize),
              subtitle: Slider(
                value: settings.watermarkSize,
                min: 0.6,
                max: 1.6,
                divisions: 10,
                onChanged: settingsCtrl.updateWatermarkSize,
              ),
            ),
          ]),

          // ---- Data & backup ----
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(title: t.dataAndBackup),
          _SettingsCard(children: [
            ListTile(
              leading: const Icon(Icons.backup_rounded),
              title: Text(t.backup),
              subtitle: Text(t.backupSub),
              onTap: () async {
                final backupService = ref.read(backupServiceProvider);
                final exportService = ref.read(exportServiceProvider);
                final path = await backupService.exportJobPhotoBackup();
                await exportService.shareFile(path);
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(t.backupCreated)));
                }
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: Text(t.restore),
              subtitle: Text(t.restoreSub),
              onTap: () async {
                final result = await FilePicker.platform
                    .pickFiles(type: FileType.custom, allowedExtensions: ['zip']);
                final path = result?.files.single.path;
                if (path == null) return;
                final backupService = ref.read(backupServiceProvider);
                final restored = await backupService.restoreJobPhotoBackup(path);
                ref.read(photoControllerProvider.notifier).reload();
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(t.restoreDone(restored))));
                }
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.auto_awesome_rounded),
              title: Text(t.loadSampleData),
              subtitle: Text(t.loadSampleDataSub),
              onTap: () => _loadSampleData(context, ref),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.delete_sweep_outlined, color: AppColors.danger),
              title: Text(t.clearSampleData, style: TextStyle(color: AppColors.danger)),
              subtitle: Text(t.clearSampleDataSub),
              onTap: () => _clearSampleData(context, ref),
            ),
          ]),

          // ---- About ----
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(title: t.about),
          if (AdService.adsEnabled) ...[
            _InfoCard(
              icon: Icons.campaign_rounded,
              title: t.monetization,
              subtitle: t.monetizationSub,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _SettingsCard(children: [
            ListTile(
              leading: const Icon(Icons.policy_outlined),
              title: Text(t.privacyPolicy),
              subtitle: Text(t.privacyPolicySub),
              onTap: () => _openUrl(context, ref, AppLinks.privacyPolicyUrl),
            ),
            if (AdService.adsEnabled) ...[
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.ads_click_rounded),
                title: Text(t.adPrivacyPreferences),
                subtitle: Text(t.adPrivacyPreferencesSub),
                onTap: () =>
                    ref.read(adServiceProvider).showPrivacyOptionsForm(),
              ),
            ],
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.support_agent_rounded),
              title: Text(t.contactSupport),
              subtitle: Text(t.contactSupportSub),
              onTap: () => _openUrl(
                  context, ref, 'mailto:${AppLinks.supportEmail}'),
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: Text('${t.appName} · v1.0.0',
                style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }

  Future<void> _loadSampleData(BuildContext context, WidgetRef ref) async {
    final t = ref.read(stringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.loadSampleDataConfirmTitle),
        content: Text(t.loadSampleDataConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.loadSampleData),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await SeedDataService.loadSampleData(ref);
    } finally {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.sampleDataLoaded)));
    }
  }

  Future<void> _clearSampleData(BuildContext context, WidgetRef ref) async {
    final t = ref.read(stringsProvider);
    if (!SeedDataService.hasSeedData(ref)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.noSampleData)));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.clearSampleDataConfirmTitle),
        content: Text(t.clearSampleDataConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.clearSampleData),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await SeedDataService.clearSampleData(ref);
    } finally {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.sampleDataCleared)));
    }
  }

  Future<void> _openUrl(BuildContext context, WidgetRef ref, String url) async {
    final t = ref.read(stringsProvider);
    final uri = Uri.parse(url);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.linkOpenFailed)));
    }
  }

  Future<void> _pickAvatar(WidgetRef ref) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) {
      await ref.read(profileControllerProvider.notifier).setPhoto(file.path);
    }
  }

  Future<void> _setOffice(BuildContext context, WidgetRef ref) async {
    final t = ref.read(stringsProvider);
    try {
      final snapshot = await ref.read(locationServiceProvider).getCurrentSnapshot();
      await ref.read(settingsControllerProvider.notifier).setOffice(
            name: snapshot.placeName,
            lat: snapshot.latitude,
            lng: snapshot.longitude,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.officeSaved)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    final t = ref.read(stringsProvider);
    final profile = ref.read(profileControllerProvider);
    final nameCtrl = TextEditingController(text: profile.name);
    final roleCtrl = TextEditingController(text: profile.role);
    final rateCtrl = TextEditingController(
        text: profile.hourlyRate == 0 ? '' : profile.hourlyRate.toStringAsFixed(0));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg,
            AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.editProfile, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                  labelText: t.name, prefixIcon: const Icon(Icons.person_outline_rounded)),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: roleCtrl,
              decoration: InputDecoration(
                  labelText: t.role, prefixIcon: const Icon(Icons.work_outline_rounded)),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: rateCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: t.hourlyRate, prefixIcon: const Icon(Icons.payments_outlined)),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () async {
                await ref.read(profileControllerProvider.notifier).save(
                      name: nameCtrl.text,
                      role: roleCtrl.text,
                      hourlyRate: double.tryParse(rateCtrl.text) ?? 0,
                    );
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.save_rounded),
              label: Text(t.save),
              style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
            ),
          ],
        ),
      ),
    );
  }

}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.rLg,
        boxShadow: AppShadows.of(context),
      ),
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.rLg,
          side: isLight
              ? BorderSide.none
              : BorderSide(color: theme.colorScheme.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.rLg,
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: isLight
                  ? AppColors.primaryPale
                  : AppColors.primary.withValues(alpha: 0.20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon,
                color: isLight ? AppColors.primaryDeep : AppColors.primarySoft,
                size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
