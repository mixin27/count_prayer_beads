import 'package:count_prayer_beads/data/counter_repository.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/data/session_repository.dart';
import 'package:count_prayer_beads/features/counter/counter_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  final t0 = DateTime(2026, 12, 13, 9);

  setUp(() {
    db = memoryDb();
    now = t0;
  });
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(testApp(db, clock: () => now));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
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

  Future<List<Session>> rows(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.sessions).get()))!;

  String chip(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('session-chip'))).data!;

  Future<void> leaveAndReturn(
    WidgetTester tester, {
    required Duration away,
  }) async {
    final b = tester.binding;
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    b.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(away);
    b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    b.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  testWidgets('the first tap starts a session with a timer', (tester) async {
    await open(tester);
    expect(find.text('Tap anywhere to start a session'), findsOneWidget);
    expect(find.byKey(const Key('session-chip')), findsNothing);

    await tapCount(tester, 1);
    expect(find.text('Tap anywhere to count'), findsOneWidget);
    expect(chip(tester), '00:00 · session');

    now = now.add(const Duration(minutes: 3, seconds: 12));
    await tester.pump(const Duration(seconds: 1));
    expect(chip(tester), '03:12 · session');

    await flush(tester);
    final s = (await rows(tester)).single;
    expect(s.status, SessionStatus.active);
    expect(s.totalCount, 1);
  });

  testWidgets('Finish shows the summary and saves the session', (tester) async {
    await open(tester);
    await tapCount(tester, 35); // one full round of 33, then 2
    await tester.tap(find.byTooltip('Undo last count'));
    await tester.pump();
    now = now.add(const Duration(minutes: 6, seconds: 42));

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Session complete'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('summary-count'))).data,
      '34',
    );
    expect(find.text('06:42'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('session-chip')), findsNothing);
    expect(find.text('Tap anywhere to start a session'), findsOneWidget);

    await flush(tester);
    final s = (await rows(tester)).single;
    expect(s.status, SessionStatus.finished);
    expect(s.totalCount, 34);
    expect(s.rounds, 1);
    expect(s.activeMs, (6 * 60 + 42) * 1000);
  });

  testWidgets('leaving the app pauses; coming back asks, Continue resumes', (
    tester,
  ) async {
    await open(tester);
    await tapCount(tester, 3);
    now = now.add(const Duration(minutes: 1));

    await leaveAndReturn(tester, away: const Duration(hours: 2));
    expect(find.text('Continue session?'), findsOneWidget);
    await flush(tester);
    expect((await rows(tester)).single.status, SessionStatus.paused);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    // The 2 hours away are not counted.
    expect(chip(tester), '01:00 · session');
    await flush(tester);
    expect((await rows(tester)).single.status, SessionStatus.active);
  });

  testWidgets('Finish session from the prompt shows the summary', (
    tester,
  ) async {
    await open(tester);
    await tapCount(tester, 4);
    await leaveAndReturn(tester, away: const Duration(minutes: 5));
    await tester.tap(find.text('Finish session'));
    await tester.pumpAndSettle();
    expect(find.text('Session complete'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await flush(tester);
    expect((await rows(tester)).single.status, SessionStatus.finished);
  });

  testWidgets('away over 12 hours finishes the session at its last tap', (
    tester,
  ) async {
    await open(tester);
    await tapCount(tester, 2);
    final lastTap = now;
    await leaveAndReturn(tester, away: const Duration(hours: 13));
    expect(find.text('Continue session?'), findsNothing);
    expect(find.byKey(const Key('session-chip')), findsNothing);
    await flush(tester);
    final s = (await rows(tester)).single;
    expect(s.status, SessionStatus.finished);
    expect(s.endedAt, lastTap);
  });

  testWidgets('a session left running by a killed app is restored paused', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final c = await CounterRepository(
        db,
        clock: () => t0,
      ).openActive(defaultName: 'Morning');
      final sessions = SessionRepository(db);
      final id = await sessions.start(c.counter.id, t0);
      await sessions.recordTap(
        id,
        countDelta: 7,
        roundsDelta: 0,
        now: t0.add(const Duration(minutes: 2)),
      );
    });
    now = t0.add(const Duration(hours: 1));
    await open(tester);

    expect(find.text('Continue session?'), findsOneWidget);
    expect(
      find.text(
        'Morning was paused when you left the app. Your count is saved.',
      ),
      findsOneWidget,
    );
    expect(find.text('7'), findsWidgets);
    expect(find.text('02:00'), findsOneWidget); // active until the last tap
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(chip(tester), '02:00 · session');
    await flush(tester);
  });

  testWidgets('lock hides the session row', (tester) async {
    await open(tester);
    await tapCount(tester, 1);
    await tester.tap(find.byTooltip('Lock controls'));
    await tester.pump();
    expect(find.byKey(const Key('session-chip')), findsNothing);
    expect(find.text('Finish'), findsNothing);
    await flush(tester);
  });
}
