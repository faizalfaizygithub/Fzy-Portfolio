import 'package:flutter/material.dart';

/// Brand palette: a charcoal, high-contrast monochrome system with one bold
/// red-orange accent. Every color used in the UI comes from here.
abstract final class AppColors {
  // Surfaces (charcoal, darkest to lightest)
  static const background = Color(0xFF141414);
  static const backgroundAlt = Color(0xFF1A1A1A);
  static const card = Color(0xFF1F1F1F);
  static const raised = Color(0xFF262626);
  static const ember = Color(0xFF2E2E2E);
  static const paper = Color(0xFFFFFFFF);
  static const cream = Color(0xFFF4F4F2);

  /// Hero stage: a soft studio backdrop, lighter in the middle.
  static const stage = Color(0xFF2B2B2B);
  static const stageEdge = Color(0xFF1B1B1B);

  // Lines
  static const border = Color(0xFF2A2A2A);
  static const borderStrong = Color(0xFF3A3A3A);

  // Ink
  static const textPrimary = Color(0xFFF4F4F2);
  static const textSecondary = Color(0xFFA6A6A6);
  static const textMuted = Color(0xFF616161);
  static const textInverse = Color(0xFF111111);

  /// The one bold color: used for the hero name, CTAs and small signals.
  static const accent = Color(0xFFEE5638);
  static const accentHover = Color(0xFFFF6A4B);
  static const onAccent = Color(0xFFFFFFFF);

  static const primary = accent;
  static const secondary = Color(0xFFA6A6A6);
  static const highlight = Color(0xFFFFFFFF);

  static const success = Color(0xFF4ADE80);
  static const error = Color(0xFFFF6B5B);

  // Per-project accents used for mockups and detail pages.
  static const healthcare = Color(0xFF5B9BD8); // Ealzo navy blue
  static const commerce = Color(0xFFC8946A); // Furnyshop walnut brown
  static const realtime = Color(0xFF34D399);
  static const social = Color(0xFFF472B6);
  static const washsouq = Color(0xFF4F8DF7);
  static const thumbi = Color(0xFFFBC52A); // Thumbi yellow
  static const sportvince = Color(0xFFD4F94E); // Sportvince lime

  static const brandGradient = LinearGradient(
    colors: [accentHover, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Silver sheen for display text.
  static const textGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFBDBDBD), Color(0xFF7A7A7A)],
  );

  /// Soft spotlight used by panels (CTA, capability cards).
  static const panelGlow = RadialGradient(
    center: Alignment(-0.5, -0.6),
    radius: 1.1,
    colors: [
      Color(0xFF383838),
      Color(0xFF242424),
      Color(0xFF1A1A1A),
      background,
    ],
    stops: [0, 0.3, 0.5, 0.75],
  );

  /// Studio backdrop behind the hero portrait.
  static const stageGlow = RadialGradient(
    center: Alignment(0.05, -0.15),
    radius: 1.05,
    colors: [Color(0xFF3A3A3A), stage, Color(0xFF222222), stageEdge],
    stops: [0, 0.35, 0.7, 1],
  );
}
