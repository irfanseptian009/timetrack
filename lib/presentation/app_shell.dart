import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_colors.dart';
import '../core/providers/app_providers.dart';
import '../core/theme/app_spacing.dart';
import '../features/attendance/attendance_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/photos/photo_hub_screen.dart';
import '../features/profile/profile_screen.dart';

class _NavEntry {
  const _NavEntry({required this.icon, required this.selectedIcon, required this.label});
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final attendanceOn = ref.watch(
      settingsControllerProvider.select((s) => s.attendanceEnabled),
    );

    // The attendance tracker is opt-in and gets its own tab — the home stays
    // photo-first either way.
    final pages = <Widget>[
      const DashboardScreen(),
      if (attendanceOn) const AttendanceScreen(),
      const PhotoHubScreen(),
      const InsightsScreen(),
      const ProfileScreen(),
    ];
    final entries = <_NavEntry>[
      _NavEntry(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: t.navHome),
      if (attendanceOn)
        _NavEntry(
          icon: Icons.punch_clock_outlined,
          selectedIcon: Icons.punch_clock_rounded,
          label: t.navAttendance,
        ),
      _NavEntry(
        icon: Icons.photo_camera_outlined,
        selectedIcon: Icons.photo_camera_rounded,
        label: t.navPhotos,
      ),
      _NavEntry(
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights_rounded,
        label: t.navInsights,
      ),
      _NavEntry(
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: t.navProfile,
      ),
    ];
    final index = _index.clamp(0, pages.length - 1);

    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: _FloatingNavDock(
        entries: entries,
        selectedIndex: index,
        onSelect: (value) => setState(() => _index = value),
      ),
    );
  }
}

/// A floating, fully-rounded nav dock: the selected item gets a glowing
/// violet-gradient capsule behind its icon, everything else stays quiet.
class _FloatingNavDock extends StatelessWidget {
  const _FloatingNavDock({
    required this.entries,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<_NavEntry> entries;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.md, 0, AppSpacing.md, (bottomInset > 0 ? bottomInset : AppSpacing.md)),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: AppRadius.rPill,
          border: isLight ? null : Border.all(color: theme.colorScheme.outline),
          boxShadow: [
            ...AppShadows.of(context, AppShadows.floating),
            BoxShadow(
              color: AppColors.primary.withValues(alpha: isLight ? 0.10 : 0.22),
              blurRadius: 28,
              offset: const Offset(0, 10),
              spreadRadius: -14,
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < entries.length; i++)
              Expanded(
                child: _NavItem(
                  entry: entries[i],
                  selected: i == selectedIndex,
                  onTap: () => onSelect(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.entry, required this.selected, required this.onTap});

  final _NavEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.rPill,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? const LinearGradient(colors: AppColors.brandGradient) : null,
            borderRadius: AppRadius.rPill,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.45),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                      spreadRadius: -6,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? entry.selectedIcon : entry.icon,
                size: 22,
                color: selected ? Colors.white : theme.colorScheme.onSurfaceVariant,
              ),
              if (selected) ...[
                const SizedBox(height: 2),
                Text(
                  entry.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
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
