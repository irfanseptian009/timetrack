import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A circular gradient progress ring with a centered value — the "goal"
/// gauge used on Insights. Full 360° track behind a rounded-cap gradient
/// arc that sweeps clockwise from the top.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.centerText,
    this.size = 84,
    this.strokeWidth = 11,
    this.gradientColors = const [Color(0xFF2DD4BF), Color(0xFF8B5CF6)],
  });

  final double progress;
  final String centerText;
  final double size;
  final double strokeWidth;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = progress.clamp(0.0, 1.0);
    return SizedBox(
      height: size,
      width: size,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        tween: Tween(begin: 0, end: clamped),
        builder: (context, t, _) => CustomPaint(
          painter: _RingPainter(
            progress: t,
            strokeWidth: strokeWidth,
            gradientColors: gradientColors,
            trackColor: theme.colorScheme.outline.withValues(alpha: 0.5),
          ),
          child: Center(
            child: Text(
              centerText,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.gradientColors,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final List<Color> gradientColors;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);

    if (progress <= 0) return;
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    final gradient = SweepGradient(
      startAngle: 0,
      endAngle: math.max(sweepAngle, 0.001),
      colors: gradientColors,
      transform: const GradientRotation(startAngle),
    );
    final arcPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.gradientColors != gradientColors;
}
