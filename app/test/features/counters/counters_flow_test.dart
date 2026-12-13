import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/features/counter/counter_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    // Phone-sized, as in the designs (390 × 844 points).
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(db));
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

  Future<void> toCounters(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
  }

  Future<void> createCounter(
    WidgetTester tester,
    String name, {
    String? custom,
  }) async {
    await tester.enterText(find.byKey(const Key('counter-name')), name);
    if (custom != null) {
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('counter-custom-target')),
        custom,
      );
    }
    await tester.ensureVisible(find.text('Save counter'));
    await tester.tap(find.text('Save counter'));
    await settle(tester);
  }

  String count(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('counter-count'))).data!;

  testWidgets('create a counter from the list and count on it', (tester) async {
    await open(tester);
    await toCounters(tester);
    expect(find.text('My counter'), findsOneWidget);
    expect(find.textContaining('Active', findRichText: true), findsOneWidget);

    await tester.tap(find.byKey(const Key('new-counter')));
    await tester.pumpAndSettle();
    expect(find.text('New counter'), findsOneWidget);

    await tester.tap(find.text('Save counter'));
    await tester.pump();
    expect(find.text('Give it a name'), findsOneWidget);

    await createCounter(tester, 'Evening', custom: '7');
    expect(find.text('Evening'), findsOneWidget);
    expect(find.textContaining('Target 7', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Evening'));
    await settle(tester);
    expect(find.text('of 7 · round 1'), findsOneWidget);
    expect(count(tester), '0');
    await flush(tester);
  });

  testWidgets('switching away from a running session saves it', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('tap-surface')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('counter-title')));
    await tester.pumpAndSettle();
    expect(find.text('Switch counter'), findsOneWidget);
    await tester.tap(find.byKey(const Key('switcher-new')));
    await tester.pumpAndSettle();
    await createCounter(tester, 'Gratitude');

    expect(find.text('Previous session saved'), findsOneWidget);
    expect(find.text('Gratitude'), findsWidgets);
    expect(find.byKey(const Key('session-chip')), findsNothing);
    await flush(tester);
    final s = (await tester.runAsync(() => db.select(db.sessions).get()))!
        .single;
    expect(s.status, SessionStatus.finished);
    expect(s.totalCount, 1);
  });

  testWidgets('editing the active counter updates the counter screen', (
    tester,
  ) async {
    await open(tester);
    await toCounters(tester);
    await tester.tap(find.byTooltip('More for My counter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit counter'), findsOneWidget);
    await tester.tap(find.text('99'));
    await tester.enterText(find.byKey(const Key('counter-name')), 'Daily');
    await tester.tap(find.text('Save counter'));
    await settle(tester);
    expect(find.text('Daily'), findsOneWidget);

    await tester.tap(find.text('Count'));
    await settle(tester);
    expect(find.text('of 99 · round 1'), findsOneWidget);
  });

  testWidgets('the last counter cannot be archived', (tester) async {
    await open(tester);
    await toCounters(tester);
    await tester.tap(find.byTooltip('More for My counter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await settle(tester);
    expect(find.text('Keep at least one counter'), findsOneWidget);
    expect(find.text('My counter'), findsOneWidget);
  });

  testWidgets('delete asks first, then the next counter becomes active', (
    tester,
  ) async {
    await open(tester);
    await toCounters(tester);
    await tester.tap(find.byKey(const Key('new-counter')));
    await tester.pumpAndSettle();
    await createCounter(tester, 'Second');

    await tester.tap(find.byTooltip('More for My counter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete My counter?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await settle(tester);

    expect(find.text('My counter deleted'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
    expect(find.textContaining('Active', findRichText: true), findsOneWidget);
  });

  testWidgets('swipe left offers archive and delete', (tester) async {
    await open(tester);
    await toCounters(tester);
    await tester.tap(find.byKey(const Key('new-counter')));
    await tester.pumpAndSettle();
    await createCounter(tester, 'Second');

    await tester.drag(find.text('Second'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    await tester.tap(find.text('Archive'));
    await settle(tester);
    expect(find.text('Second archived'), findsOneWidget);
    expect(find.text('Second'), findsNothing);
  });
}
