import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/design_system/widgets/history_widgets.dart';
import 'package:count_prayer_beads/design_system/widgets/stat_tile.dart';
import 'package:count_prayer_beads/features/counter/counter_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late DateTime now;

  setUp(() {
    db = memoryDb();
    now = DateTime(2026, 12, 13, 9);
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(db, clock: () => now));
    await settle(tester);
  }

  Future<void> flush(WidgetTester tester) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await tester.runAsync(
      () => container.read(counterControllerProvider.notifier).flush(),
    );
  }

  Future<void> countAndFinish(WidgetTester tester, int n) async {
    for (var i = 0; i < n; i++) {
      await tester.tap(find.byKey(const Key('tap-surface')));
    }
    await tester.pump();
    now = now.add(const Duration(minutes: 4));
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    await flush(tester);
  }

  String tile(WidgetTester tester, String label) => tester
      .widget<StatTile>(
        find.byWidgetPredicate((w) => w is StatTile && w.label == label),
      )
      .value;

  testWidgets('empty history invites you to start counting', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
    await tester.tap(find.text('History'));
    await settle(tester);

    expect(find.text('No history yet'), findsOneWidget);
    await tester.tap(find.text('Start counting'));
    await settle(tester);
    expect(find.text('Tap anywhere to start a session'), findsOneWidget);
  });

  testWidgets('a finished session shows in History with the streak', (
    tester,
  ) async {
    await open(tester);
    await countAndFinish(tester, 5);
    await tester.tap(find.text('View history'));
    await settle(tester);

    expect(find.text('1-day streak'), findsOneWidget);
    expect(find.text('Best 1 day'), findsOneWidget);
    expect(tile(tester, 'Today'), '5');
    expect(tile(tester, 'This week'), '5');
    expect(tile(tester, 'All time'), '5');
    expect(find.text('December'), findsOneWidget);
    expect(find.text('My counter'), findsOneWidget);
    expect(find.text('Today, 9:00 AM · 04:00'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(ValueRow), matching: find.text('5')),
      findsOneWidget,
    );
  });

  testWidgets('History updates live and keeps earlier days', (tester) async {
    await open(tester);
    await countAndFinish(tester, 3);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Next day: two in a row.
    now = DateTime(2026, 12, 14, 8);
    await countAndFinish(tester, 2);
    await tester.tap(find.text('View history'));
    await settle(tester);

    expect(find.text('2-day streak'), findsOneWidget);
    expect(tile(tester, 'Today'), '2');
    expect(tile(tester, 'All time'), '5');
    expect(find.byType(ValueRow), findsNWidgets(2));
    expect(find.textContaining('Yesterday, 9:00 AM'), findsOneWidget);
  });

  testWidgets('month arrows move back to the first counted month', (
    tester,
  ) async {
    await open(tester);
    await countAndFinish(tester, 1);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    now = DateTime(2027, 1, 3, 9);
    await countAndFinish(tester, 1);
    await tester.tap(find.text('View history'));
    await settle(tester);

    expect(find.text('January'), findsOneWidget);
    await tester.tap(find.byKey(const Key('month-back')));
    await tester.pump();
    expect(find.text('December 2026'), findsOneWidget);
    // Nothing earlier was counted.
    expect(
      tester.widget<IconButton>(find.byKey(const Key('month-back'))).onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('month-forward')));
    await tester.pump();
    expect(find.text('January'), findsOneWidget);
  });

  testWidgets('counter stats open from the Counters list', (tester) async {
    await open(tester);
    await countAndFinish(tester, 7);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);

    await tester.tap(find.byTooltip('More for My counter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stats'));
    await settle(tester);

    expect(find.text('Last 14 days'), findsOneWidget);
    expect(tile(tester, 'Today'), '7');
    expect(tile(tester, 'Best day'), '7');
    expect(tile(tester, 'Day streak'), '1');
    expect(
      find.text('All time · since December 13 · target 33'),
      findsOneWidget,
    );
    expect(find.byType(DayBars), findsOneWidget);
    expect(find.text('Today, 9:00 AM'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Counters'), findsWidgets);
    expect(find.text('Last 14 days'), findsNothing);
  });
}
