import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// A compact, themed selectable pill used for filters and quick tags.
/// Selected chips flip to deep ink with white text.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final selectedBg = scheme.tertiary;
    final selectedFg = scheme.onTertiary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.rPill,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: selected
                ? selectedBg
                : (isLight ? scheme.surfaceContainerHighest : scheme.surface),
            borderRadius: AppRadius.rPill,
            border: isLight ? null : Border.all(color: scheme.outline),
            boxShadow: selected ? null : AppShadows.of(context),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? selectedFg : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected ? selectedFg : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
