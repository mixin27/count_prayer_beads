import 'dart:async';

import 'package:count_prayer_beads/app/app.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/data/providers.dart';
import 'package:count_prayer_beads/design_system/haptics.dart';
import 'package:count_prayer_beads/features/counter/volume_keys.dart';
import 'package:count_prayer_beads/features/settings/domain/app_settings.dart';
import 'package:count_prayer_beads/features/settings/settings_providers.dart';
import 'package:count_prayer_beads/features/widgets/widget_launch.dart';
import 'package:count_prayer_beads/features/widgets/widget_sync.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

AppDatabase memoryDb() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// The app on an in-memory database, haptics off, fake volume keys and
/// widgets, optional fixed [clock] and starting [settings] (onboarding
/// already done unless they say so).
ProviderScope testApp(
  AppDatabase db, {
  DateTime Function()? clock,
  AppSettings? settings,
  VolumeKeys? volumeKeys,
  WidgetPublisher? widgets,
  WidgetLaunchSource? launches,
}) => ProviderScope(
  overrides: [
    databaseProvider.overrideWithValue(db),
    if (clock != null) clockProvider.overrideWithValue(clock),
    initialSettingsProvider.overrideWithValue(
      settings ?? const AppSettings(onboarded: true),
    ),
    hapticsProvider.overrideWithValue(const CalmHaptics(HapticStrength.off)),
    volumeKeysProvider.overrideWithValue(volumeKeys ?? FakeVolumeKeys()),
    widgetPublisherProvider.overrideWithValue(widgets ?? FakeWidgets()),
    widgetLaunchSourceProvider.overrideWithValue(
      launches ?? FakeWidgetLaunches(),
    ),
  ],
  child: const CountPrayerBeadsApp(),
);

/// Volume keys without a platform: records arming, [press] fakes a button.
class FakeVolumeKeys implements VolumeKeys {
  final _presses = StreamController<void>.broadcast();
  bool armed = false;

  @override
  Stream<void> get presses => _presses.stream;

  @override
  Future<void> setArmed(bool armed) async => this.armed = armed;

  /// What MainActivity sends; it sends nothing while disarmed.
  void press() {
    if (armed) _presses.add(null);
  }
}

/// Records what the app would show on the home-screen widgets.
class FakeWidgets implements WidgetPublisher {
  final published = <String>[];

  @override
  Future<void> publish(String json) async => published.add(json);
}

/// Widget taps under test control.
class FakeWidgetLaunches implements WidgetLaunchSource {
  FakeWidgetLaunches({this.initialUri});

  final Uri? initialUri;
  final _clicks = StreamController<Uri?>.broadcast();

  void tap(Uri uri) => _clicks.add(uri);

  @override
  Future<Uri?> initial() async => initialUri;

  @override
  Stream<Uri?> get clicks => _clicks.stream;
}
