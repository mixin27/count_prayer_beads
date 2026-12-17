import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../design_system/haptics.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/history_widgets.dart';
import '../../design_system/widgets/settings_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import 'archived_counters_screen.dart';
import 'domain/app_settings.dart';
import 'settings_providers.dart';

/// Settings: appearance, feedback, counting and general. Every change is
/// applied and saved at once. See the "Settings" screen design.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final archived = ref.watch(archivedCountersProvider).value?.length;
    void set(AppSettings Function(AppSettings s) change) =>
        ref.read(settingsProvider.notifier).update(change);

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          CalmSpace.s4,
          0,
          CalmSpace.s4,
          CalmSpace.s6,
        ),
        children: [
          GroupLabel(l.settingsAppearance),
          RowGroup(
            children: [
              SettingRow(
                title: l.settingsTheme,
                trailing: CalmSegmented(
                  value: s.theme,
                  options: [
                    (ThemeChoice.dark, l.themeDark),
                    (ThemeChoice.light, l.themeLight),
                    (ThemeChoice.system, l.themeAuto),
                  ],
                  onChanged: (v) => set((s) => s.copyWith(theme: v)),
                ),
              ),
              SettingRow(
                title: l.settingsCounterView,
                trailing: CalmSegmented(
                  value: s.counterView,
                  options: [
                    (CounterViewMode.ring, l.viewRing),
                    (CounterViewMode.beads, l.viewBeads),
                  ],
                  onChanged: (v) => set((s) => s.copyWith(counterView: v)),
                ),
              ),
            ],
          ),
          GroupLabel(l.settingsFeedback),
          RowGroup(
            children: [
              SettingRow(
                title: l.settingsHaptics,
                trailing: CalmSegmented(
                  value: s.haptics,
                  options: [
                    (HapticStrength.off, l.hapticsOff),
                    (HapticStrength.light, l.hapticsLight),
                    (HapticStrength.strong, l.hapticsStrong),
                  ],
                  onChanged: (v) {
                    set((s) => s.copyWith(haptics: v));
                    // Let the user feel the new strength.
                    CalmHaptics(v).tick();
                  },
                ),
              ),
              _SwitchRow(
                title: l.settingsSound,
                value: s.sound,
                onChanged: (v) => set((s) => s.copyWith(sound: v)),
              ),
            ],
          ),
          GroupLabel(l.settingsCounting),
          RowGroup(
            children: [
              _SwitchRow(
                title: l.settingsKeepAwake,
                subtitle: l.settingsKeepAwakeHint,
                value: s.keepAwake,
                onChanged: (v) => set((s) => s.copyWith(keepAwake: v)),
              ),
              _SwitchRow(
                title: l.settingsLeftHanded,
                subtitle: l.settingsLeftHandedHint,
                value: s.leftHanded,
                onChanged: (v) => set((s) => s.copyWith(leftHanded: v)),
              ),
              // Android lets an app read the volume buttons; iOS doesn't.
              if (Theme.of(context).platform == TargetPlatform.android)
                _SwitchRow(
                  key: const Key('settings-volume-keys'),
                  title: l.settingsVolumeKeys,
                  subtitle: l.settingsVolumeKeysHint,
                  value: s.volumeKeys,
                  onChanged: (v) => set((s) => s.copyWith(volumeKeys: v)),
                ),
            ],
          ),
          GroupLabel(l.settingsGeneral),
          RowGroup(
            children: [
              SettingRow(
                key: const Key('settings-archived'),
                title: l.settingsArchived,
                subtitle: archived == null
                    ? null
                    : l.settingsArchivedCount(archived),
                trailing: Icon(Icons.chevron_right, color: c.textMuted),
                onTap: () => context.go(Routes.archivedCounters),
              ),
              SettingRow(
                title: l.settingsPrivacy,
                subtitle: l.settingsPrivacyBody,
              ),
              SettingRow(
                key: const Key('settings-replay-onboarding'),
                title: l.settingsReplayOnboarding,
                trailing: Icon(Icons.chevron_right, color: c.textMuted),
                onTap: () => context.go(Routes.onboarding),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A row whose whole surface toggles its switch.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SettingRow(
    title: title,
    subtitle: subtitle,
    onTap: () => onChanged(!value),
    trailing: CalmSwitch(value: value, onChanged: onChanged),
  );
}
