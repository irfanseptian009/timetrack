import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_spacing.dart';

enum WorkStatus { off, working, onBreak }

/// A pill badge with a glowing dot that reflects the current work status.
/// Set [glass] when the badge sits on a vivid gradient: it becomes a frosted
/// white pill so it stays readable on any hue.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    required this.label,
    this.glass = false,
  });

  final WorkStatus status;
  final String label;
  final bool glass;

  Color get _color => switch (status) {
        WorkStatus.working => AppColors.success,
        WorkStatus.onBreak => AppColors.warning,
        WorkStatus.off => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    final dotColor = glass && status == WorkStatus.off ? Colors.white : _color;
    final fg = glass ? Colors.white : _color;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: glass
            ? Colors.white.withValues(alpha: 0.22)
            : _color.withValues(alpha: 0.14),
        borderRadius: AppRadius.rPill,
        border: Border.all(
          color: glass
              ? Colors.white.withValues(alpha: 0.35)
              : _color.withValues(alpha: 0.40),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: dotColor.withValues(alpha: 0.7),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
