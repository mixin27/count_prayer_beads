import 'package:flutter/foundation.dart';

import '../../../design_system/haptics.dart';

/// Theme setting. Dark is the default; "Auto" follows the system.
enum ThemeChoice { system, dark, light }

/// How the counter screen draws progress.
enum CounterViewMode { ring, beads }

/// The user's preferences. Stored as key/value rows in the `settings` table
/// by [toMap] and [AppSettings.fromMap]; unknown or missing values fall back
/// to the defaults.
@immutable
class AppSettings {
  const AppSettings({
    this.theme = ThemeChoice.dark,
    this.counterView = CounterViewMode.ring,
    this.haptics = HapticStrength.light,
    this.sound = false,
    this.keepAwake = true,
    this.leftHanded = false,
    this.volumeKeys = false,
    this.onboarded = false,
  });

  final ThemeChoice theme;
  final CounterViewMode counterView;
  final HapticStrength haptics;
  final bool sound;
  final bool keepAwake;
  final bool leftHanded;

  /// Android only: the volume buttons count while the counter is open.
  final bool volumeKeys;

  /// Onboarding was finished or skipped; it no longer opens on launch.
  final bool onboarded;

  static const _theme = 'theme';
  static const _view = 'counter_view';
  static const _haptics = 'haptics';
  static const _sound = 'sound';
  static const _keepAwake = 'keep_awake';
  static const _leftHanded = 'left_handed';
  static const _volumeKeys = 'volume_keys';
  static const _onboarded = 'onboarded';

  /// Keys this class owns in the `settings` table.
  static const keys = {
    _theme,
    _view,
    _haptics,
    _sound,
    _keepAwake,
    _leftHanded,
    _volumeKeys,
    _onboarded,
  };

  factory AppSettings.fromMap(Map<String, String> m) {
    const d = AppSettings();
    T pick<T extends Enum>(List<T> values, String key, T fallback) =>
        values.asNameMap()[m[key]] ?? fallback;
    bool flag(String key, bool fallback) => switch (m[key]) {
      'true' => true,
      'false' => false,
      _ => fallback,
    };
    return AppSettings(
      theme: pick(ThemeChoice.values, _theme, d.theme),
      counterView: pick(CounterViewMode.values, _view, d.counterView),
      haptics: pick(HapticStrength.values, _haptics, d.haptics),
      sound: flag(_sound, d.sound),
      keepAwake: flag(_keepAwake, d.keepAwake),
      leftHanded: flag(_leftHanded, d.leftHanded),
      volumeKeys: flag(_volumeKeys, d.volumeKeys),
      onboarded: flag(_onboarded, d.onboarded),
    );
  }

  Map<String, String> toMap() => {
    _theme: theme.name,
    _view: counterView.name,
    _haptics: haptics.name,
    _sound: '$sound',
    _keepAwake: '$keepAwake',
    _leftHanded: '$leftHanded',
    _volumeKeys: '$volumeKeys',
    _onboarded: '$onboarded',
  };

  AppSettings copyWith({
    ThemeChoice? theme,
    CounterViewMode? counterView,
    HapticStrength? haptics,
    bool? sound,
    bool? keepAwake,
    bool? leftHanded,
    bool? volumeKeys,
    bool? onboarded,
  }) => AppSettings(
    theme: theme ?? this.theme,
    counterView: counterView ?? this.counterView,
    haptics: haptics ?? this.haptics,
    sound: sound ?? this.sound,
    keepAwake: keepAwake ?? this.keepAwake,
    leftHanded: leftHanded ?? this.leftHanded,
    volumeKeys: volumeKeys ?? this.volumeKeys,
    onboarded: onboarded ?? this.onboarded,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.counterView == counterView &&
      other.haptics == haptics &&
      other.sound == sound &&
      other.keepAwake == keepAwake &&
      other.leftHanded == leftHanded &&
      other.volumeKeys == volumeKeys &&
      other.onboarded == onboarded;

  @override
  int get hashCode => Object.hash(
    theme,
    counterView,
    haptics,
    sound,
    keepAwake,
    leftHanded,
    volumeKeys,
    onboarded,
  );
}
