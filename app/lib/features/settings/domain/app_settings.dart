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
  });

  final ThemeChoice theme;
  final CounterViewMode counterView;
  final HapticStrength haptics;
  final bool sound;
  final bool keepAwake;
  final bool leftHanded;

  static const _theme = 'theme';
  static const _view = 'counter_view';
  static const _haptics = 'haptics';
  static const _sound = 'sound';
  static const _keepAwake = 'keep_awake';
  static const _leftHanded = 'left_handed';

  /// Keys this class owns in the `settings` table.
  static const keys = {
    _theme,
    _view,
    _haptics,
    _sound,
    _keepAwake,
    _leftHanded,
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
    );
  }

  Map<String, String> toMap() => {
    _theme: theme.name,
    _view: counterView.name,
    _haptics: haptics.name,
    _sound: '$sound',
    _keepAwake: '$keepAwake',
    _leftHanded: '$leftHanded',
  };

  AppSettings copyWith({
    ThemeChoice? theme,
    CounterViewMode? counterView,
    HapticStrength? haptics,
    bool? sound,
    bool? keepAwake,
    bool? leftHanded,
  }) => AppSettings(
    theme: theme ?? this.theme,
    counterView: counterView ?? this.counterView,
    haptics: haptics ?? this.haptics,
    sound: sound ?? this.sound,
    keepAwake: keepAwake ?? this.keepAwake,
    leftHanded: leftHanded ?? this.leftHanded,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.counterView == counterView &&
      other.haptics == haptics &&
      other.sound == sound &&
      other.keepAwake == keepAwake &&
      other.leftHanded == leftHanded;

  @override
  int get hashCode =>
      Object.hash(theme, counterView, haptics, sound, keepAwake, leftHanded);
}
