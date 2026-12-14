import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/features/counter/counter_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

String countText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('counter-count'))).data!;

Future<void> tapCount(WidgetTester tester, int n) async {
  for (var i = 0; i < n; i++) {
    await tester.tap(find.byKey(const Key('tap-surface')));
  }
  await tester.pump();
}

/// Lets queued database writes finish (drift runs them on real async).
Future<void> settleWrites(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byKey(const Key('tap-surface'))),
  );
  await tester.runAsync(
    () => container.read(counterControllerProvider.notifier).flush(),
  );
}

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(testApp(db));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('taps count and are written to the database', (tester) async {
    await open(tester);
    expect(countText(tester), '0');
    await tapCount(tester, 5);
    expect(countText(tester), '5');
    expect(find.text('of 33 · round 1'), findsOneWidget);

    await settleWrites(tester);
    final rows = await tester.runAsync(() => db.select(db.counterStates).get());
    expect(rows!.single.currentCount, 5);
  });

  testWidgets(
    'reaching the target shows round complete, next tap starts round 2',
    (tester) async {
      await open(tester);
      await tapCount(tester, 33);
      expect(countText(tester), '33');
      expect(find.text('Round complete · 1 round'), findsOneWidget);
      await tapCount(tester, 1);
      expect(countText(tester), '1');
      expect(find.text('of 33 · round 2'), findsOneWidget);
      await settleWrites(tester);
    },
  );

  testWidgets('undo and confirmed reset', (tester) async {
    await open(tester);
    await tapCount(tester, 3);
    await tester.tap(find.byTooltip('Undo last count'));
    await tester.pump();
    expect(countText(tester), '2');

    await tester.tap(find.byTooltip('Reset count'));
    await tester.pumpAndSettle();
    expect(find.text('Reset this count?'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(countText(tester), '0');
    await settleWrites(tester);
  });

  testWidgets(
    'lock disables edge controls but taps still count; hold to unlock',
    (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip('Lock controls'));
      await tester.pump();
      expect(find.text('Locked · taps still count'), findsOneWidget);

      await tester.tap(find.byTooltip('Undo last count'), warnIfMissed: false);
      await tapCount(tester, 2);
      expect(countText(tester), '2');

      await tester.longPress(find.byTooltip('Hold to unlock controls'));
      await tester.pump();
      expect(find.text('Tap anywhere to count'), findsOneWidget);
      await settleWrites(tester);
    },
  );

  testWidgets('menu opens the Counters tab with bottom nav', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('system back in a tab returns to the counter, not out', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // A page inside a tab pops back to its tab first.
    final archived = find.text('Archived counters');
    await tester.scrollUntilVisible(archived, 200);
    await tester.runAsync(
      () => Scrollable.ensureVisible(tester.element(archived), alignment: 0.5),
    );
    await tester.pumpAndSettle();
    await tester.tap(archived);
    await tester.pumpAndSettle();
    expect(find.text('Nothing archived'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Keep screen awake'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tap-surface')), findsOneWidget);
  });
}
