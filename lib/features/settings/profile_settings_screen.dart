import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final photoState = ref.watch(photoControllerProvider);
    final attendance = ref.watch(attendanceControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.offline_bolt_rounded)),
              title: const Text('Offline Mode Aktif'),
              subtitle: Text(
                '${photoState.items.length} job photo tersimpan lokal • ${attendance.records.length} data absensi',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: settings.remindersEnabled,
                  onChanged: (enabled) {
                    ref.read(settingsControllerProvider.notifier).toggleReminders(enabled);
                  },
                  title: const Text('Check-in / Check-out reminders'),
                ),
                const Divider(height: 0),
                SwitchListTile(
                  value: settings.darkMode,
                  onChanged: (enabled) {
                    ref.read(settingsControllerProvider.notifier).toggleDarkMode(enabled);
                  },
                  title: const Text('Dark mode'),
                ),
                const Divider(height: 0),
                SwitchListTile(
                  value: settings.watermarkEnabled,
                  onChanged: (enabled) {
                    ref.read(settingsControllerProvider.notifier).toggleWatermark(enabled);
                  },
                  title: const Text('Watermark job photo'),
                  subtitle: const Text('Tampilkan timestamp & lokasi pada preview foto'),
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.layers_rounded),
                  title: const Text('Watermark style'),
                  subtitle: Text(settings.watermarkStyle),
                  trailing: DropdownButton<String>(
                    value: settings.watermarkStyle,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'classic', child: Text('classic')),
                      DropdownMenuItem(value: 'compact', child: Text('compact')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      ref.read(settingsControllerProvider.notifier).updateWatermarkStyle(value);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('Monetisasi Iklan'),
              subtitle: const Text(
                'Banner tampil di halaman Job Photo/Reports. Interstitial setelah aksi non-kritis.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
