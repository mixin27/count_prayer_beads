import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/data/routine_repository.dart';
import 'package:count_prayer_beads/design_system/tokens.dart';
import 'package:count_prayer_beads/features/counter/counter_controller.dart';
import 'package:count_prayer_beads/features/routines/domain/routine_run.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  final t0 = DateTime(2026, 12, 13, 21);

  setUp(() {
    db = memoryDb();
    now = t0;
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(testApp(db, clock: () => now));
    await settle(tester);
  }

  Future<int> saveRoutine(WidgetTester tester, List<int> targets) async {
    final labels = ['Breathe', 'Gratitude', 'Peace'];
    return (await tester.runAsync(
      () => RoutineRepository(db).create(
        RoutineDraft(
          name: 'Evening',
          steps: [
            for (var i = 0; i < targets.length; i++)
              RoutineStepDef(label: labels[i], target: targets[i]),
          ],
        ),
      ),
    ))!;
  }

  Future<void> tapCount(WidgetTester tester, int n) async {
    for (var i = 0; i < n; i++) {
      await tester.tap(find.byKey(const Key('tap-surface')));
    }
    await tester.pump();
  }

  Future<void> flush(WidgetTester tester) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await tester.runAsync(
      () => container.read(counterControllerProvider.notifier).flush(),
    );
  }

  String text(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  /// Start the routine from the counter-name switcher.
  Future<void> startFromSwitcher(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('counter-title')));
    await tester.pumpAndSettle();
    expect(find.text('ROUTINES'), findsOneWidget);
    await tester.tap(find.text('Evening'));
    await tester.pumpAndSettle();
  }

  testWidgets('make a routine, run it to the summary, see it in History', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();
    expect(find.text('No routines yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('new-counter')));
    await tester.pumpAndSettle();
    expect(find.text('New routine'), findsWidgets);
    await tester.enterText(find.byKey(const Key('routine-name')), 'Evening');
    await tester.enterText(find.byKey(const Key('step-label-0')), 'Breathe');
    await tester.enterText(find.byKey(const Key('step-target-0')), '2');
    await tester.enterText(find.byKey(const Key('step-label-1')), 'Peace');
    await tester.enterText(find.byKey(const Key('step-target-1')), '1');
    await tester.tap(find.byKey(const Key('routine-save')));
    await settle(tester);
    expect(find.text('Routine saved'), findsOneWidget);
    expect(find.text('Breathe 2 → Peace 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Start Evening'));
    await settle(tester);
    expect(text(tester, 'routine-step-label'), 'Breathe');
    expect(text(tester, 'session-chip'), '00:00 · step 1 of 2');
    expect(text(tester, 'counter-caption'), 'of 2 · next: Peace 1');

    await tapCount(tester, 2);
    expect(text(tester, 'counter-count'), '2');
    expect(text(tester, 'counter-caption'), 'Step complete · next: Peace');
    // Screen readers hear the step's count, not the counter's own.
    expect(
      tester.getSemantics(find.byKey(const Key('tap-surface'))),
      isSemantics(value: '2'),
    );

    now = now.add(const Duration(minutes: 2));
    await tapCount(tester, 1);
    // The finished step stays on screen through the bloom; taps are ignored.
    expect(text(tester, 'routine-step-label'), 'Peace');
    expect(text(tester, 'counter-caption'), 'Routine complete');
    expect(find.text('Tap anywhere to count'), findsOneWidget);
    await tapCount(tester, 1);
    await tester.pump(CalmDuration.bloom);
    await tester.pumpAndSettle();

    expect(find.text('Routine complete'), findsOneWidget);
    expect(text(tester, 'summary-count'), '3');
    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('Target 2'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);

    await flush(tester);
    final session = (await tester.runAsync(
      () => db.select(db.sessions).getSingle(),
    ))!;
    expect(session.routineId, isNotNull);
    expect(session.counterId, isNull);
    expect(session.status, SessionStatus.finished);
    expect((session.totalCount, session.rounds), (3, 2));
    final steps = (await tester.runAsync(
      () => (db.select(
        db.sessionSteps,
      )..orderBy([(s) => OrderingTerm(expression: s.stepIndex)])).get(),
    ))!;
    expect([for (final s in steps) s.count], [2, 1]);
    // The counter underneath was not counted.
    expect(
      await tester.runAsync(() => db.select(db.dailyTotals).get()),
      isEmpty,
    );

    await tester.tap(find.text('View history'));
    await settle(tester);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.textContaining('2 steps'), findsOneWidget);
  });

  testWidgets('undo, skip and finish early; a counter session is saved '
      'first', (tester) async {
    await saveRoutine(tester, [2, 2]);
    await open(tester);
    await tapCount(tester, 1);

    await startFromSwitcher(tester);
    expect(find.text('Previous session saved'), findsOneWidget);
    expect(text(tester, 'routine-step-label'), 'Breathe');
    expect(find.byTooltip('Reset count'), findsNothing);

    await tapCount(tester, 1);
    await tester.tap(find.byTooltip('Undo last count'));
    await tester.pump();
    expect(text(tester, 'counter-count'), '0');

    await tester.tap(find.byTooltip('Skip to next step'));
    await tester.pump();
    expect(text(tester, 'routine-step-label'), 'Gratitude');
    expect(text(tester, 'counter-caption'), 'of 2 · last step');

    await tapCount(tester, 1);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Routine ended early'), findsOneWidget);
    expect(find.text('0 of 2'), findsOneWidget);
    expect(text(tester, 'summary-count'), '1');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Tap anywhere to start a session'), findsOneWidget);
    expect(find.byKey(const Key('routine-step-label')), findsNothing);

    await flush(tester);
    final rows = (await tester.runAsync(() => db.select(db.sessions).get()))!;
    expect(rows.map((s) => s.status), everyElement(SessionStatus.finished));
    expect([for (final s in rows) s.routineId != null], [false, true]);
  });

  testWidgets('a running routine is restored after a restart and asks to '
      'continue', (tester) async {
    await saveRoutine(tester, [2, 2]);
    await open(tester);
    await startFromSwitcher(tester);
    await tapCount(tester, 3);
    expect(text(tester, 'routine-step-label'), 'Gratitude');
    await flush(tester);

    // A fresh app on the same database, as after the app was killed.
    await tester.pumpWidget(const SizedBox());
    now = now.add(const Duration(minutes: 5));
    await open(tester);

    expect(find.text('Continue session?'), findsOneWidget);
    expect(find.textContaining('Evening · step 2 of 2'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(text(tester, 'routine-step-label'), 'Gratitude');
    expect(text(tester, 'counter-count'), '1');

    await tapCount(tester, 1);
    await tester.pump(CalmDuration.bloom);
    await tester.pumpAndSettle();
    expect(find.text('Routine complete'), findsOneWidget);
    expect(text(tester, 'summary-count'), '4');
  });
}
