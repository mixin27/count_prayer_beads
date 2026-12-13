import 'package:count_prayer_beads/design_system/theme.dart';
import 'package:count_prayer_beads/design_system/tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, c) in [
    ('dark', CalmColors.dark),
    ('light', CalmColors.light),
  ]) {
    test('$name text meets WCAG AA on bg', () {
      expect(_contrast(c.textPrimary, c.bg), greaterThanOrEqualTo(4.5));
      expect(_contrast(c.textSecondary, c.bg), greaterThanOrEqualTo(4.5));
      expect(_contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
    });
  }

  test('theme exposes Calm tokens', () {
    final t = buildCalmTheme(Brightness.dark);
    expect(t.extension<CalmTokens>()!.colors.bg, CalmColors.dark.bg);
  });
}
