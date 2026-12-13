import 'package:count_prayer_beads/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tapping the counter surface counts up', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CountPrayerBeadsApp()));
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tap-surface')));
    await tester.tap(find.byKey(const Key('tap-surface')));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('menu opens the Counters tab with bottom nav', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CountPrayerBeadsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Coming in the next build step.'), findsOneWidget);
  });
}
