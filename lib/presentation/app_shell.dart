import 'package:flutter/material.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/photos/photo_hub_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/settings/profile_settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  final _pages = const [
    PhotoHubScreen(),
    DashboardScreen(),
    ReportsScreen(),
    ProfileSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          setState(() => _index = value);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.camera_alt_rounded), label: 'Job Photo'),
          NavigationDestination(icon: Icon(Icons.fact_check_rounded), label: 'Attendance'),
          NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.settings_rounded), label: 'Settings'),
        ],
      ),
    );
  }
}
