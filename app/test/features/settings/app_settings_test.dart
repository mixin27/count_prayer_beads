import 'package:count_prayer_beads/data/counter_repository.dart';
import 'package:count_prayer_beads/data/settings_repository.dart';
import 'package:count_prayer_beads/design_system/haptics.dart';
import 'package:count_prayer_beads/features/settings/domain/app_settings.dart';
import 'package:count_prayer_beads/features/settings/settings_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  test('defaults: dark, ring, light haptics, awake, right-handed', () {
    const s = AppSettings();
    expect(s.theme, ThemeChoice.dark);
    expect(s.counterView, CounterViewMode.ring);
    expect(s.haptics, HapticStrength.light);
    expect(s.sound, isFalse);
    expect(s.keepAwake, isTrue);
    expect(s.leftHanded, isFalse);
    expect(s.volumeKeys, isFalse);
  });

  test('round-trips through a map', () {
    const s = AppSettings(
      theme: ThemeChoice.system,
      counterView: CounterViewMode.beads,
      haptics: HapticStrength.strong,
      sound: true,
      keepAwake: false,
      leftHanded: true,
      volumeKeys: true,
    );
    expect(AppSettings.fromMap(s.toMap()), s);
    expect(s.toMap().keys.toSet(), AppSettings.keys);
  });

  test('unknown or missing values fall back to defaults', () {
    final s = AppSettings.fromMap({
      'theme': 'sepia',
      'haptics': 'strong',
      'keep_awake': 'maybe',
    });
    expect(s, const AppSettings(haptics: HapticStrength.strong));
  });

  test('saved settings load back, other keys untouched', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final counters = CounterRepository(db);
    await counters.openActive(defaultName: 'My counter');
    final active = await counters.activeId();

    // A database with counters counts as onboarded.
    expect(await loadSettings(db), const AppSettings(onboarded: true));
    const s = AppSettings(
      theme: ThemeChoice.light,
      leftHanded: true,
      onboarded: true,
    );
    await SettingsRepository(db).save(s.toMap());
    await SettingsRepository(db).save(s.copyWith(sound: true).toMap());

    expect(await loadSettings(db), s.copyWith(sound: true));
    expect(await counters.activeId(), active);
  });

  test('a fresh install is not onboarded until it says so', () async {
    final db = memoryDb();
    addTearDown(db.close);
    expect((await loadSettings(db)).onboarded, isFalse);
    await SettingsRepository(db)
        .save(const AppSettings(onboarded: true).toMap());
    expect((await loadSettings(db)).onboarded, isTrue);
  });
}
