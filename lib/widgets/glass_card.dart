import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// Signature Atelier surface: a warm-white panel that floats on the porcelain
/// canvas with a soft shadow. Used for hero panels and key cards.
///
/// (Kept its historical name from the previous design language so call sites
/// stay untouched; `blur` is accepted for compatibility but no longer used.)
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.radius = AppRadius.lg,
    this.gradient,
    this.onTap,
    this.blur = 0,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final double blur;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final fill = tint ?? theme.colorScheme.surface;

    final card = Container(
      decoration: BoxDecoration(
        color: gradient == null ? fill : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: isLight ? null : Border.all(color: theme.colorScheme.outline),
        boxShadow: AppShadows.of(context),
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: card,
      ),
    );
  }
}
