import 'package:flutter/material.dart';

/// Nebula design language — dark-first, pitch black with electric violet
/// gradients and neon accents.
///
/// Philosophy: surfaces stay near-black and quiet so glowing gradients and
/// data can lead the eye — the look of a serious, professional tool.
class AppColors {
  const AppColors._();

  // Ink — used for CTAs on the light theme (dark theme flips to white pills).
  static const Color ink = Color(0xFF17141F);
  static const Color inkSoft = Color(0xFF2A2634);

  // Brand accents (shared between themes)
  static const Color primary = Color(0xFF8B5CF6); // electric violet
  static const Color primarySoft = Color(0xFFA78BFA);
  static const Color primaryPale = Color(0xFFEDE7FD); // lavender chip (light)
  static const Color primaryDeep = Color(0xFF6D28D9); // icon on pale chip
  static const Color accent = Color(0xFF2DD4BF); // neon teal
  static const Color accentSoft = Color(0xFF5EEAD4);
  static const Color accentPale = Color(0xFFD5F6F0);

  // Semantic (vivid on black, still composed on white)
  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFACC15);
  static const Color danger = Color(0xFFFB7185);
  static const Color info = Color(0xFF60A5FA);

  // ---- Dark (primary experience) — pitch black ----
  static const Color bg = Color(0xFF060509);
  static const Color surface = Color(0xFF100F16); // cards
  static const Color surfaceHi = Color(0xFF18161F); // elevated cards
  static const Color stroke = Color(0xFF272430);
  static const Color textPrimary = Color(0xFFF5F3FA);
  static const Color textMuted = Color(0xFF9C97AA);

  // ---- Light (refined counterpart) ----
  static const Color bgLight = Color(0xFFF4F3F8);
  static const Color surfaceLight = Color(0xFFFDFDFE);
  static const Color surfaceHiLight = Color(0xFFFFFFFF);
  static const Color strokeLight = Color(0xFFE6E3EE);
  static const Color textPrimaryLight = Color(0xFF17141F);
  static const Color textMutedLight = Color(0xFF7B7588);

  // Gradients
  /// Nebula hero — luminous orchid → electric violet → deep indigo.
  static const List<Color> nebulaGradient = [
    Color(0xFFC26BF7),
    Color(0xFF8B5CF6),
    Color(0xFF4C2ED9),
  ];
  static const List<Color> brandGradient = [Color(0xFFA855F7), Color(0xFF6D28D9)];
  static const List<Color> accentGradient = [accentSoft, accent];
  static const List<Color> inkGradient = [Color(0xFF262230), Color(0xFF131018)];
  static const List<Color> dangerGradient = [Color(0xFFF43F5E), Color(0xFFBE123C)];

  // Legacy aliases kept so older references still compile.
  static const List<Color> sunsetGradient = nebulaGradient;
  static const Color secondary = accent;
  static const Color card = surface;
  static const Color background = bg;
}
