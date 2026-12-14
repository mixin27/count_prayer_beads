import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/features/counter/counter_controller.dart';
import 'package:count_prayer_beads/features/settings/domain/app_settings.dart';
import 'package:count_prayer_beads/features/settings/settings_providers.dart';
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

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await settle(tester);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  Future<void> flush(WidgetTester tester) async {
    final c = container(tester);
    await tester.runAsync(() async {
      await c.read(settingsProvider.notifier).flush();
      await c.read(counterControllerProvider.notifier).flush();
    });
  }

  Future<String?> savedOnboarded(WidgetTester tester) async {
    final row = await tester.runAsync(
      () => (db.select(
        db.settings,
      )..where((s) => s.key.equals('onboarded'))).getSingleOrNull(),
    );
    return row?.value;
  }

  Future<List<Counter>> counters(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.counters).get()))!;

  testWidgets('first launch: three cards, then the first counter', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(db, settings: const AppSettings()));
    await settle(tester);

    expect(find.text('A quiet place to count'), findsOneWidget);
    await next(tester);
    expect(find.text('Tap anywhere, eyes closed'), findsOneWidget);
    await next(tester);
    expect(find.text('Set up your first counter'), findsOneWidget);
    expect(find.text('Start counting'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('onboarding-name')), 'Morning');
    await tester.tap(find.text('99'));
    await tester.pump();
    await next(tester);

    expect(find.byKey(const Key('tap-surface')), findsOneWidget);
    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('of 99 · round 1'), findsOneWidget);

    await flush(tester);
    final all = await counters(tester);
    expect([for (final c in all) (c.name, c.target)], [('Morning', 99)]);
    expect(await savedOnboarded(tester), 'true');
  });

  testWidgets('a custom target must be a number in range', (tester) async {
    await tester.pumpWidget(testApp(db, settings: const AppSettings()));
    await settle(tester);
    await next(tester);
    await next(tester);
    await tester.tap(find.text('Custom'));
    await tester.pump();
    await next(tester);
    expect(find.text('Use a number from 1 to 100,000'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('onboarding-custom-target')),
      '50',
    );
    await next(tester);
    expect(find.text('of 50 · round 1'), findsOneWidget);
    // An empty name falls back to the default.
    expect(find.text('My counter'), findsOneWidget);
  });

  testWidgets('Skip opens the counter and is remembered', (tester) async {
    await tester.pumpWidget(testApp(db, settings: const AppSettings()));
    await settle(tester);
    await tester.tap(find.byKey(const Key('onboarding-skip')));
    await settle(tester);

    expect(find.byKey(const Key('tap-surface')), findsOneWidget);
    expect(find.text('My counter'), findsOneWidget);
    await flush(tester);
    expect(await savedOnboarded(tester), 'true');
    expect(await counters(tester), hasLength(1));
  });

  testWidgets('Replay from Settings adds a counter and switches to it', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(db));
    await settle(tester);
    await tester.tap(find.byKey(const Key('tap-surface')));
    await tester.pump();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    final replay = find.byKey(const Key('settings-replay-onboarding'));
    await tester.scrollUntilVisible(replay, 200);
    // Clear of the bottom navigation bar.
    await tester.runAsync(
      () => Scrollable.ensureVisible(tester.element(replay), alignment: 0.5),
    );
    await tester.pumpAndSettle();
    await tester.tap(replay);
    await settle(tester);

    expect(find.text('A quiet place to count'), findsOneWidget);
    await next(tester);
    await next(tester);
    await tester.enterText(find.byKey(const Key('onboarding-name')), 'Evening');
    await next(tester);

    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('Tap anywhere to start a session'), findsOneWidget);
    await flush(tester);
    expect(
      [for (final c in await counters(tester)) c.name],
      ['My counter', 'Evening'],
    );
    // The session on the first counter was saved when switching.
    final sessions = (await tester.runAsync(
      () => db.select(db.sessions).get(),
    ))!;
    expect(sessions.single.status, SessionStatus.finished);
  });
}
