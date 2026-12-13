import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Font family. Bundle Manrope (OFL) under `assets/fonts/` to use it offline;
/// until then the platform sans is used.
const String kCalmFontFamily = 'Manrope';

/// Gives widgets access to Calm tokens: `context.calm.accent`.
@immutable
class CalmTokens extends ThemeExtension<CalmTokens> {
  const CalmTokens(this.colors);

  final CalmColors colors;

  @override
  CalmTokens copyWith({CalmColors? colors}) =>
      CalmTokens(colors ?? this.colors);

  @override
  CalmTokens lerp(covariant CalmTokens? other, double t) => other == null
      ? this
      : CalmTokens(CalmColors.lerp(colors, other.colors, t));
}

extension CalmContext on BuildContext {
  CalmColors get calm => Theme.of(this).extension<CalmTokens>()!.colors;
}

/// Calm type scale. Every count uses tabular figures.
abstract final class CalmText {
  static const _tnum = [FontFeature.tabularFigures()];

  static const countDisplay = TextStyle(
    fontSize: 112,
    height: 1,
    fontWeight: FontWeight.w300,
    letterSpacing: -2,
    fontFeatures: _tnum,
  );
  static const countMd = TextStyle(
    fontSize: 48,
    height: 52 / 48,
    fontWeight: FontWeight.w300,
    fontFeatures: _tnum,
  );
  static const countLg = TextStyle(
    fontSize: 64,
    height: 68 / 64,
    fontWeight: FontWeight.w300,
    fontFeatures: _tnum,
  );

  /// Stat tile figures.
  static const statValue = TextStyle(
    fontSize: 26,
    height: 32 / 26,
    fontWeight: FontWeight.w300,
    fontFeatures: _tnum,
  );
  static const titleLg = TextStyle(
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w600,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  );
  static const caption = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  );
}

ThemeData buildCalmTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? CalmColors.dark : CalmColors.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.accentSoft,
    onPrimaryContainer: c.accent,
    secondary: c.accent,
    onSecondary: c.onAccent,
    error: c.danger,
    onError: c.onAccent,
    surface: c.bg,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceContainerLowest: c.bg,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surfaceRaised,
    surfaceContainerHighest: c.surfaceRaised,
    outline: c.divider,
    outlineVariant: c.divider,
    scrim: c.scrim,
  );

  final textTheme =
      TextTheme(
        headlineSmall: CalmText.titleLg,
        titleLarge: CalmText.title,
        bodyLarge: CalmText.body,
        bodyMedium: CalmText.body,
        labelLarge: CalmText.label,
        bodySmall: CalmText.caption,
        labelSmall: CalmText.caption,
      ).apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
        fontFamily: kCalmFontFamily,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: kCalmFontFamily,
    textTheme: textTheme,
    scaffoldBackgroundColor: c.bg,
    dividerColor: c.divider,
    splashFactory: NoSplash.splashFactory,
    extensions: [CalmTokens(c)],
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: CalmText.titleLg.copyWith(
        color: c.textPrimary,
        fontFamily: kCalmFontFamily,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.accentSoft,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => CalmText.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: s.contains(WidgetState.selected) ? c.accent : c.textMuted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? c.accent : c.textMuted,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        minimumSize: const Size(kCalmMinTouch, 48),
        textStyle: CalmText.label,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CalmRadius.md),
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      showDragHandle: true,
      dragHandleColor: c.divider,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CalmRadius.lg),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceRaised,
      hintStyle: CalmText.body.copyWith(color: c.textMuted),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: CalmSpace.s4,
        vertical: CalmSpace.s3,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CalmRadius.md),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CalmRadius.md),
        borderSide: BorderSide(color: c.accent),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CalmRadius.md),
        borderSide: BorderSide(color: c.danger),
      ),
      errorStyle: CalmText.caption.copyWith(color: c.danger),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onAccent : c.textMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accent : c.surfaceRaised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accent : c.divider,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.surfaceRaised,
      contentTextStyle: CalmText.body.copyWith(color: c.textPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CalmRadius.md),
      ),
      elevation: 0,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionHandleColor: c.accent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CalmRadius.lg),
      ),
    ),
  );
}
