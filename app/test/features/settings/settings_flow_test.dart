import 'package:count_prayer_beads/data/counter_repository.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/design_system/widgets/bead_string.dart';
import 'package:count_prayer_beads/design_system/widgets/progress_ring.dart';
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

  Future<void> open(WidgetTester tester, {AppSettings? settings}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(db, settings: settings));
    await settle(tester);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  Future<void> flush(WidgetTester tester) async {
    final c = container(tester);
    await tester.runAsync(() async {
      await c.read(counterControllerProvider.notifier).flush();
      await c.read(settingsProvider.notifier).flush();
    });
  }

  Future<void> toSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester);
  }

  Future<void> toCounter(WidgetTester tester) async {
    await tester.tap(find.text('Count'));
    await settle(tester);
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

  testWidgets('theme changes at once and is saved', (tester) async {
    await open(tester);
    expect(brightness(tester), Brightness.dark);
    await toSettings(tester);

    await tester.tap(find.text('Light').first);
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.light);

    await flush(tester);
    final saved = await tester.runAsync(() => loadSettings(db));
    expect(saved!.theme, ThemeChoice.light);
  });

  testWidgets('starts with saved settings', (tester) async {
    await open(
      tester,
      settings: const AppSettings(
        theme: ThemeChoice.light,
        counterView: CounterViewMode.beads,
        onboarded: true,
      ),
    );
    expect(brightness(tester), Brightness.light);
    expect(find.byType(BeadString), findsOneWidget);
    expect(find.byType(ProgressRing), findsNothing);
  });

  testWidgets('counter view follows the setting both ways', (tester) async {
    await open(tester);
    expect(find.byType(ProgressRing), findsOneWidget);

    await toSettings(tester);
    await tester.tap(find.text('Beads'));
    await tester.pumpAndSettle();
    await toCounter(tester);
    expect(find.byType(BeadString), findsOneWidget);

    // The toggle on the counter screen changes the setting too.
    await tester.tap(find.byTooltip('Switch to ring view'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressRing), findsOneWidget);
    expect(
      container(tester).read(settingsProvider).counterView,
      CounterViewMode.ring,
    );
    await flush(tester);
  });

  testWidgets('left-handed layout mirrors the edge controls', (tester) async {
    await open(tester);
    double x(String tooltip) =>
        tester.getCenter(find.byTooltip(tooltip).first).dx;
    expect(x('Undo last count'), lessThan(x('Lock controls')));
    expect(x('Menu'), lessThan(x('Switch to bead view')));

    await toSettings(tester);
    await tester.tap(find.text('Left-handed layout'));
    await tester.pumpAndSettle();
    expect(container(tester).read(settingsProvider).leftHanded, isTrue);
    await toCounter(tester);

    expect(x('Undo last count'), greaterThan(x('Lock controls')));
    expect(x('Menu'), greaterThan(x('Switch to bead view')));
    await flush(tester);
  });

  testWidgets('restore and delete archived counters', (tester) async {
    await open(tester);
    final repo = CounterRepository(db);
    await tester.runAsync(() async {
      const draft = CounterDraft(
        name: 'Evening',
        target: 33,
        autoReset: true,
        colorIndex: 0,
      );
      final evening = await repo.create(draft);
      final night = await repo.create(
        const CounterDraft(
          name: 'Night',
          target: 99,
          autoReset: true,
          colorIndex: 1,
        ),
      );
      await repo.archive(evening);
      await repo.archive(night);
    });
    await toSettings(tester);
    await tester.scrollUntilVisible(find.text('2 counters'), 200);
    expect(find.text('2 counters'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-archived')));
    await settle(tester);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('Night'), findsOneWidget);

    await tester.tap(find.text('Restore').last);
    await settle(tester);
    expect(find.text('Evening restored'), findsOneWidget);
    expect(find.text('Evening'), findsNothing);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await settle(tester);
    expect(find.text('Nothing archived'), findsOneWidget);

    await tester.tap(find.text('Counters'));
    await settle(tester);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('Night'), findsNothing);
  });
}
