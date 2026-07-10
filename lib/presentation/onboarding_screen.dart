import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_colors.dart';
import '../core/providers/app_providers.dart';
import '../core/theme/app_spacing.dart';
import '../widgets/primary_button.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  /// Usage mode picked on the final page. Photo-first is the default.
  bool _withAttendance = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final settings = ref.read(settingsControllerProvider.notifier);
    await settings.setAttendanceEnabled(_withAttendance);
    await settings.markOnboardingSeen();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final theme = Theme.of(context);

    final features = [
      (
        icon: Icons.photo_camera_rounded,
        gradient: AppColors.nebulaGradient,
        title: t.onboardTitle1,
        desc: t.onboardDesc1,
      ),
      (
        icon: Icons.folder_copy_rounded,
        gradient: AppColors.accentGradient,
        title: t.onboardTitle2,
        desc: t.onboardDesc2,
      ),
      (
        icon: Icons.insights_rounded,
        gradient: AppColors.brandGradient,
        title: t.onboardTitle3,
        desc: t.onboardDesc3,
      ),
    ];
    final pageCount = features.length + 1; // + usage-mode page
    final isLast = _index == pageCount - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(t.onboardSkip),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pageCount,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  if (i == features.length) {
                    return _ModeChoicePage(
                      withAttendance: _withAttendance,
                      onChanged: (v) => setState(() => _withAttendance = v),
                    );
                  }
                  final page = features[i];
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 180,
                          width: 180,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(56),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: page.gradient,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: page.gradient.last.withValues(alpha: 0.45),
                                blurRadius: 44,
                                offset: const Offset(0, 18),
                                spreadRadius: -8,
                              ),
                            ],
                          ),
                          child: Icon(page.icon, size: 84, color: Colors.white),
                        ),
                        const SizedBox(height: AppSpacing.xxxl),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          page.desc,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pageCount; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: i == _index ? 26 : 8,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? AppColors.primary
                          : theme.colorScheme.outline,
                      borderRadius: AppRadius.rPill,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: PrimaryButton(
                label: isLast ? t.onboardStart : t.onboardNext,
                icon: isLast
                    ? Icons.rocket_launch_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: () {
                  if (isLast) {
                    _finish();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Final onboarding step: photo-only vs photo + personal attendance.
class _ModeChoicePage extends ConsumerWidget {
  const _ModeChoicePage({
    required this.withAttendance,
    required this.onChanged,
  });

  final bool withAttendance;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.modeTitle, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            t.modeSub,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _ModeCard(
            icon: Icons.photo_camera_rounded,
            title: t.modePhotoOnly,
            description: t.modePhotoOnlyDesc,
            selected: !withAttendance,
            onTap: () => onChanged(false),
          ),
          const SizedBox(height: AppSpacing.md),
          _ModeCard(
            icon: Icons.punch_clock_rounded,
            title: t.modeWithAttendance,
            description: t.modeWithAttendanceDesc,
            selected: withAttendance,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: AppRadius.rLg,
            border: Border.all(
              color: selected ? AppColors.primary : theme.colorScheme.outline,
              width: selected ? 1.8 : 1,
            ),
            boxShadow: [
              if (selected)
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.28),
                  blurRadius: 26,
                  offset: const Offset(0, 10),
                  spreadRadius: -8,
                )
              else if (isLight)
                ...AppShadows.card,
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(colors: AppColors.brandGradient)
                      : null,
                  color: selected
                      ? null
                      : (isLight
                          ? AppColors.primaryPale
                          : AppColors.primary.withValues(alpha: 0.16)),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 23,
                  color: selected
                      ? Colors.white
                      : (isLight ? AppColors.primaryDeep : AppColors.primarySoft),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(description, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? AppColors.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
