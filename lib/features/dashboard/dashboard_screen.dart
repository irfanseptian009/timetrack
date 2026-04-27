import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/ad_service.dart';
import '../../core/utils/date_time_utils.dart';
import '../../widgets/attendance_action_button.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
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

  Future<void> _handleAttendanceTap() async {
    final controller = ref.read(attendanceControllerProvider.notifier);
    final isWorking = ref.read(attendanceControllerProvider).activeRecord != null;

    final error = isWorking ? await controller.checkOut() : await controller.checkIn();

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    if (isWorking) {
      await ref.read(adServiceProvider).tryShowInterstitial(AdTrigger.checkout);
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendance = ref.watch(attendanceControllerProvider);
    final controller = ref.read(attendanceControllerProvider.notifier);

    final active = attendance.activeRecord;
    final now = attendance.nowUtc;
    final timer = active == null
        ? '00:00:00'
        : DateTimeUtils.formatDuration(active.durationAt(now));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance (Tambahan)'),
      ),
      floatingActionButton: AttendanceActionButton(
        isWorking: active != null,
        busy: attendance.isLoading,
        onPressed: _handleAttendanceTap,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Attendance',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  StatusBadge(isWorking: active != null),
                  const SizedBox(height: 14),
                  Text(
                    timer,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    active == null ? 'Ready to start working' : 'Live work duration',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 130,
              child: Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Today hours',
                      value: DateTimeUtils.formatDuration(controller.todayDuration),
                      icon: Icons.today_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Weekly hours',
                      value: DateTimeUtils.formatDuration(controller.weeklyDuration),
                      icon: Icons.calendar_view_week_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Attendance',
                      value: controller.attendanceCountToday.toString(),
                      icon: Icons.how_to_reg_rounded,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Quick Status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active == null
                          ? 'Not working currently.'
                          : 'Checked in at ${DateTimeUtils.formatDateTime(active.checkInUtc.toLocal())}',
                    ),
                    if (active != null) ...[
                      const SizedBox(height: 6),
                      Text('Location: ${active.checkInLocation}'),
                    ],
                  ],
                ),
              ),
            ),
            if (_bannerReady && _bannerAd != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: _bannerAd!.size.height.toDouble(),
                width: _bannerAd!.size.width.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
