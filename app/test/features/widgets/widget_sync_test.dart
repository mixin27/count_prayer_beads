import 'dart:convert';

import 'package:count_prayer_beads/data/counter_repository.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/features/counter/counter_controller.dart';
import 'package:count_prayer_beads/features/settings/domain/app_settings.dart';
import 'package:count_prayer_beads/features/widgets/widget_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late FakeWidgets widgets;
  final now = DateTime(2026, 12, 17, 9, 30);

  setUp(() {
    db = memoryDb();
    widgets = FakeWidgets();
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> createCounters(WidgetTester tester) async {
    await tester.runAsync(() async {
      final repo = CounterRepository(db, clock: () => now);
      for (final name in ['Morning', 'Evening']) {
        await repo.create(
          CounterDraft(name: name, target: 33, autoReset: true, colorIndex: 0),
        );
      }
    });
  }

  Future<void> open(
    WidgetTester tester, {
    FakeWidgetLaunches? launches,
    AppSettings? settings,
  }) async {
    await tester.pumpWidget(
      testApp(
        db,
        clock: () => now,
        widgets: widgets,
        launches: launches,
        settings: settings,
      ),
    );
    await settle(tester);
  }

  Future<void> tapAndFlush(WidgetTester tester, int n) async {
    for (var i = 0; i < n; i++) {
      await tester.tap(find.byKey(const Key('tap-surface')));
    }
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await tester.runAsync(
      () => container.read(counterControllerProvider.notifier).flush(),
    );
    await settle(tester);
  }

  Map<String, Object?> last() =>
      jsonDecode(widgets.published.last) as Map<String, Object?>;

  testWidgets('publishes the active counter once the app opens', (
    tester,
  ) async {
    await createCounters(tester);
    await open(tester);

    expect(widgets.published, isNotEmpty);
    expect(last()['name'], 'Morning');
    expect(last()['count'], 0);
    expect(last()['day'], '2026-12-17');
  });

  testWidgets('counting pushes at most every two seconds, then the latest', (
    tester,
  ) async {
    await createCounters(tester);
    await open(tester);
    final before = widgets.published.length;

    await tapAndFlush(tester, 3);
    expect(widgets.published.length, before, reason: 'held by the throttle');

    await tester.pump(kWidgetPushInterval);
    expect(widgets.published.length, before + 1);
    expect(last()['count'], 3);
    expect(last()['today'], 3);
    expect(last()['streak'], 1);
  });

  testWidgets('leaving the app pushes a pending change right away', (
    tester,
  ) async {
    await createCounters(tester);
    await open(tester);
    await tapAndFlush(tester, 2);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(last()['count'], 2);
  });

  testWidgets('nothing is published before onboarding is done', (tester) async {
    await open(tester, settings: const AppSettings());
    await tester.pump(kWidgetPushInterval);
    expect(widgets.published, isEmpty);
  });

  testWidgets('a widget tap opens the counter it showed', (tester) async {
    await createCounters(tester);
    final launches = FakeWidgetLaunches();
    await open(tester, launches: launches);
    expect(find.text('Morning'), findsOneWidget);

    launches.tap(Uri.parse('beads://counter?id=2&homeWidget'));
    await settle(tester);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('Morning'), findsNothing);
  });

  testWidgets('a cold start from a widget opens that counter', (tester) async {
    await createCounters(tester);
    await open(
      tester,
      launches: FakeWidgetLaunches(
        initialUri: Uri.parse('beads://counter?id=2&homeWidget'),
      ),
    );
    expect(find.text('Evening'), findsOneWidget);
  });
}
