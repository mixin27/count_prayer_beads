import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/features/counter/counter_controller.dart';
import 'package:count_prayer_beads/features/counter/volume_keys.dart';
import 'package:count_prayer_beads/features/settings/domain/app_settings.dart';
import 'package:count_prayer_beads/features/settings/settings_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late FakeVolumeKeys keys;
  setUp(() {
    db = memoryDb();
    keys = FakeVolumeKeys();
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, {bool volumeKeys = true}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        db,
        settings: AppSettings(onboarded: true, volumeKeys: volumeKeys),
        volumeKeys: keys,
      ),
    );
    await settle(tester);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  String count(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('counter-count'))).data!;

  Future<void> press(WidgetTester tester, int n) async {
    for (var i = 0; i < n; i++) {
      keys.press();
      await tester.pump();
    }
  }

  Future<void> flush(WidgetTester tester) async {
    final c = container(tester);
    await tester.runAsync(() async {
      await c.read(counterControllerProvider.notifier).flush();
      await c.read(settingsProvider.notifier).flush();
    });
  }

  testWidgets('off by default: the buttons stay volume buttons', (
    tester,
  ) async {
    await open(tester, volumeKeys: false);
    expect(keys.armed, isFalse);
    await press(tester, 2);
    expect(count(tester), '0');
  });

  testWidgets('on: each press counts and is saved', (tester) async {
    await open(tester);
    expect(keys.armed, isTrue);
    await press(tester, 3);
    expect(count(tester), '3');

    await flush(tester);
    final rows = await tester.runAsync(() => db.select(db.counterStates).get());
    expect(rows!.single.currentCount, 3);
  });

  testWidgets('lock mode still counts', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Lock controls'));
    await tester.pumpAndSettle();
    await press(tester, 2);
    expect(count(tester), '2');
    await flush(tester);
  });

  testWidgets('a sheet over the counter disarms them until it closes', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('My counter'));
    await tester.pumpAndSettle();
    expect(keys.armed, isFalse);
    await press(tester, 2);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(keys.armed, isTrue);
    expect(count(tester), '0');
    await flush(tester);
  });

  testWidgets('leaving the counter screen disarms them', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(keys.armed, isFalse);

    // Turning the setting off from here keeps them off on return.
    await tester.tap(find.text('Count with volume buttons'));
    await tester.pumpAndSettle();
    expect(container(tester).read(settingsProvider).volumeKeys, isFalse);

    await tester.tap(find.text('Count'));
    await settle(tester);
    expect(keys.armed, isFalse);
    await flush(tester);
  });

  Future<void> toSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester);
  }

  testWidgets('the setting is shown on Android', (tester) async {
    await open(tester, volumeKeys: false);
    await toSettings(tester);
    expect(find.text('Count with volume buttons'), findsOneWidget);
    await flush(tester);
  });

  testWidgets('iOS has no such setting', (tester) async {
    await open(tester, volumeKeys: false);
    await toSettings(tester);
    expect(find.text('Count with volume buttons'), findsNothing);
    await flush(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  group('PlatformVolumeKeys', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('beads/volume_keys');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('arms over the channel and reports presses', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      final keys = PlatformVolumeKeys();
      var presses = 0;
      final sub = keys.presses.listen((_) => presses++);

      await keys.setArmed(true);
      expect(calls.single.method, 'setArmed');
      expect(calls.single.arguments, true);

      await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(const MethodCall('press')),
        (_) {},
      );
      await Future<void>.delayed(Duration.zero);
      expect(presses, 1);
      await sub.cancel();
    });

    test('no native side is fine', () async {
      await PlatformVolumeKeys().setArmed(true);
    });
  });
}
