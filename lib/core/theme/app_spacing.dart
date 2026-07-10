import 'package:flutter/material.dart';

/// Spacing & radius tokens for a consistent rhythm across the app.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  // Common gaps as widgets
  static const Widget gapXs = SizedBox(height: xs, width: xs);
  static const Widget gapSm = SizedBox(height: sm, width: sm);
  static const Widget gapMd = SizedBox(height: md, width: md);
  static const Widget gapLg = SizedBox(height: lg, width: lg);
  static const Widget gapXl = SizedBox(height: xl, width: xl);
  static const Widget gapXxl = SizedBox(height: xxl, width: xxl);

  static const Widget vGapSm = SizedBox(height: sm);
  static const Widget vGapMd = SizedBox(height: md);
  static const Widget vGapLg = SizedBox(height: lg);
  static const Widget vGapXl = SizedBox(height: xl);
  static const Widget vGapXxl = SizedBox(height: xxl);
}

/// Generous rounding is the signature of the Atelier look: cards read as
/// soft pebbles, controls as pills.
class AppRadius {
  const AppRadius._();

  static const double sm = 14;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 32;
  static const double pill = 999;

  static BorderRadius get rSm => BorderRadius.circular(sm);
  static BorderRadius get rMd => BorderRadius.circular(md);
  static BorderRadius get rLg => BorderRadius.circular(lg);
  static BorderRadius get rXl => BorderRadius.circular(xl);
  static BorderRadius get rPill => BorderRadius.circular(pill);
}

/// Soft, warm shadows that make cards float above the porcelain canvas.
/// On dark surfaces shadows read as mud, so [of] returns none there.
class AppShadows {
  const AppShadows._();

  /// Resting card.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x14140E2E),
      blurRadius: 24,
      offset: Offset(0, 10),
      spreadRadius: -8,
    ),
    BoxShadow(color: Color(0x08000000), blurRadius: 3, offset: Offset(0, 1)),
  ];

  /// Hero panels & floating controls.
  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x24140E2E),
      blurRadius: 36,
      offset: Offset(0, 16),
      spreadRadius: -10,
    ),
    BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static List<BoxShadow> of(BuildContext context, [List<BoxShadow> base = card]) =>
      Theme.of(context).brightness == Brightness.dark ? const [] : base;
}
