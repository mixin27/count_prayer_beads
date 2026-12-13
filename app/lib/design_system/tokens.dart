import 'dart:ui' show Color;

/// Calm design tokens. Source of truth: `docs/design-system/tokens.json`
/// (mirrors the published Calm design system). Keep names 1:1 with it.
///
/// Dark is the first and default theme.
class CalmColors {
  const CalmColors({
    required this.bg,
    required this.surface,
    required this.surfaceRaised,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.success,
    required this.danger,
    required this.scrim,
  });

  final Color bg;
  final Color surface;
  final Color surfaceRaised;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color success;
  final Color danger;
  final Color scrim;

  static const dark = CalmColors(
    bg: Color(0xFF0F1312),
    surface: Color(0xFF161B1A),
    surfaceRaised: Color(0xFF1F2524),
    divider: Color(0xFF2A3130),
    textPrimary: Color(0xFFECEFED),
    textSecondary: Color(0xFFA9B2AF),
    textMuted: Color(0xFF7D8784),
    accent: Color(0xFF8FBFAE),
    accentSoft: Color(0xFF1F3530),
    onAccent: Color(0xFF0F1312),
    success: Color(0xFFA6CF9C),
    danger: Color(0xFFE59A8F),
    scrim: Color(0x99000000),
  );

  static const light = CalmColors(
    bg: Color(0xFFF6F5F1),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFEFEEE9),
    divider: Color(0xFFE2E0D9),
    textPrimary: Color(0xFF1B201F),
    textSecondary: Color(0xFF4D5654),
    textMuted: Color(0xFF646D6A),
    accent: Color(0xFF3F7A68),
    accentSoft: Color(0xFFDCEBE5),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF3D7A45),
    danger: Color(0xFFB4473A),
    scrim: Color(0x661B201F),
  );

  static CalmColors lerp(CalmColors a, CalmColors b, double t) => CalmColors(
    bg: Color.lerp(a.bg, b.bg, t)!,
    surface: Color.lerp(a.surface, b.surface, t)!,
    surfaceRaised: Color.lerp(a.surfaceRaised, b.surfaceRaised, t)!,
    divider: Color.lerp(a.divider, b.divider, t)!,
    textPrimary: Color.lerp(a.textPrimary, b.textPrimary, t)!,
    textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
    textMuted: Color.lerp(a.textMuted, b.textMuted, t)!,
    accent: Color.lerp(a.accent, b.accent, t)!,
    accentSoft: Color.lerp(a.accentSoft, b.accentSoft, t)!,
    onAccent: Color.lerp(a.onAccent, b.onAccent, t)!,
    success: Color.lerp(a.success, b.success, t)!,
    danger: Color.lerp(a.danger, b.danger, t)!,
    scrim: Color.lerp(a.scrim, b.scrim, t)!,
  );

  /// Counter colours a user can pick (first = accent).
  static const counterSwatches = <Color>[
    Color(0xFF8FBFAE),
    Color(0xFFC8B48A),
    Color(0xFF8AA0B8),
    Color(0xFFC49A9A),
    Color(0xFFA3A39A),
  ];
}

/// 4-pt spacing scale.
abstract final class CalmSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s12 = 48;
}

abstract final class CalmRadius {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 28;
  static const double full = 9999;
}

abstract final class CalmDuration {
  static const tick = Duration(milliseconds: 120);
  static const move = Duration(milliseconds: 240);
  static const bloom = Duration(milliseconds: 600);
}

/// Minimum touch target for every control.
const double kCalmMinTouch = 44;
