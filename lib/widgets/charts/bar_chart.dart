import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class BarChartDatum {
  const BarChartDatum({required this.label, required this.value, this.highlight = false});
  final String label;
  final double value;
  final bool highlight;
}

/// A lightweight, dependency-free bar chart with rounded bars and labels.
class MiniBarChart extends StatelessWidget {
  const MiniBarChart({
    super.key,
    required this.data,
    this.height = 160,
    this.valueFormatter,
  });

  final List<BarChartDatum> data;
  final double height;
  final String Function(double value)? valueFormatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxValue = data.fold<double>(0, (m, d) => d.value > m ? d.value : m);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final datum in data)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (datum.value > 0 && valueFormatter != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        valueFormatter!(datum.value),
                        style: theme.textTheme.labelMedium?.copyWith(fontSize: 10),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      tween: Tween(begin: 0, end: datum.value / safeMax),
                      builder: (context, t, _) {
                        final barHeight = (height - 44) * t;
                        return Container(
                          height: barHeight.clamp(3, height),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: datum.highlight
                                  ? AppColors.accentGradient
                                  : [
                                      AppColors.primary.withValues(alpha: 0.55),
                                      AppColors.primarySoft,
                                    ],
                            ),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    datum.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontSize: 11,
                      color: datum.highlight
                          ? AppColors.accent
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: datum.highlight ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
