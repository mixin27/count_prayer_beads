# Architecture

## Principles

1. **Never lose a count.** Every tap is written to SQLite immediately. The app can be killed at any moment.
2. **Offline and private.** No network, no account. All data is on the device.
3. **Eyes-free.** The counter screen is one tap surface; feedback is haptic first.
4. **Pure logic, thin UI.** Counting, rounds, sessions, routines and streaks are plain Dart, unit tested without Flutter.

## Stack

| Concern | Choice |
| --- | --- |
| UI | Flutter, Material from the `material_ui` package, Calm design system |
| State | `flutter_riverpod` |
| Navigation | `go_router` |
| Storage | `drift` (SQLite) via `drift_flutter` |
| Screen awake | `wakelock_plus` |
| Haptics | `HapticFeedback` (`flutter/services`) behind `CalmHaptics` |
| i18n | `flutter_localizations` + ARB files (`app/lib/l10n`) |

## Layers

```
app/lib/
  main.dart            opens the database, reads settings, ProviderScope + app
  app/                 MaterialApp.router, router, bottom-nav shell
  design_system/       Calm tokens, theme, haptics, shared widgets
  features/
    counter/           counter screen (ring / beads), tap logic, lock mode
    sessions/          session lifecycle: start, pause, resume, finish, summary
    routines/          routine list, editor, runner
    counters/          counters list, create / edit
    history/           streaks, calendar, session list, counter stats
    settings/          theme, view, haptics, toggles
    onboarding/        3-card first run
  data/                drift database, tables, DAOs, repositories
  l10n/                ARB sources + generated localizations
```

Each feature holds: `*_screen.dart` (widgets), `*_controller.dart` (Riverpod notifier), and `domain/` for pure logic when it has any. Features talk to `data/` only through repositories.

## Data model (SQLite, drift)

| Table | Columns |
| --- | --- |
| `counters` | id, name, target, auto_reset, color, sort_order, created_at, archived |
| `counter_state` | counter_id, current_count, rounds_completed, updated_at (written on every tap) |
| `daily_totals` | counter_id, date (local), total |
| `sessions` | id, counter_id?, routine_id?, started_at, last_tap_at, ended_at?, active_ms, resumed_at?, total_count, rounds, status (active / paused / finished) |
| `session_steps` | session_id, step_index, label, target, count (a copy of each step as it was run) |
| `routines` | id, name, sort_order, created_at |
| `routine_steps` | routine_id, idx, label, target |
| `settings` | key, value |

Schema history: v1 counters, counter_states, daily_totals, settings; v2 sessions; v3 routines, routine_steps, session_steps. Each upgrade has a step in `AppDatabase.migration` and a test that opens a database at the old version (`test/data/migration_test.dart`).

## Sessions and routines

- A **session** starts on the first tap. Active time is `active_ms` plus the running span since `resumed_at`. Leaving the app (`AppLifecycleListener.onHide`) pauses the timer; coming back (`onShow`) shows "Continue session?". A session paused for more than 12 hours is finished at its last tap. If the app was killed mid-session, the next launch pauses it at its last known moment and asks the same question.
- Each tap's counter write and session write share one transaction.
- A **routine** is an ordered list of steps (label + target). Running one is a session with `routine_id` set and no counter; the stepping rules are pure Dart in `features/routines/domain/routine_run.dart`. Reaching a step's target plays the step haptic and holds the full count; the next tap counts 1 on the next step, so no tap is lost to a transition. Skip moves on without counting. The last target finishes the session with a per-step summary.
- Each step a run reaches is copied into `session_steps` (label, target, count), so editing or deleting the routine later never changes history. On launch an open routine session is rebuilt from those rows plus the routine's remaining steps.
- The counter controller runs routines too: one session at a time, one write queue, one lifecycle listener. Starting a routine finishes an open counter session, and picking a counter finishes a running routine. The active counter stays underneath and is not counted while a routine runs.
- Routine taps have no counter, so they are not in `daily_totals`. History adds them from routine sessions, on the local day each session started, so streaks include them.

## Navigation

- `/`: the counter, full screen, no bottom nav. It opens on launch at the last active counter.
- `/onboarding`: the three first-launch cards, full screen. The router starts here until the `onboarded` setting is true; `loadSettings` treats a database that already has counters as onboarded. Settings → Replay onboarding opens it again.
- `/counters`, `/history`, `/settings`: tabs of a `StatefulShellRoute` with the bottom nav. "Count" in the nav returns to `/`.
- `/counters/:id` (counter stats) and `/settings/archived` (archived counters) are nested in their tabs.
- Raw SQL writes use `customUpdate(..., updates: {table})`, never `customStatement`, so streams watching that table re-emit.
- Settings live as key/value rows in `settings` (`AppSettings.toMap` / `fromMap`, unknown values fall back to defaults). `main` reads them before `runApp` and passes them in through `initialSettingsProvider`; `settingsProvider` holds the current value and saves each change in order. `hapticsProvider` follows the haptics setting.
- History reads (`HistoryRepository`) are streams over `daily_totals` and finished `sessions`; streaks and totals are computed in `features/history/domain` (pure Dart, local calendar days via UTC dates so clock changes never skip a day).
- Sheets (switcher, edit counter, edit routine, summaries) are modal bottom sheets on the root navigator (`useRootNavigator: true`), so they cover the bottom nav. They are not routes.

See the flow diagram in [`design/screens/project/Flow.dc.html`](../design/screens/project/Flow.dc.html).

## Home-screen widgets

The widgets show the count and open the app; they never count. The app stays the only writer to the database, so "every tap is saved" doesn't depend on them.

- **Snapshot.** `features/widgets/domain/widget_snapshot.dart` builds one JSON value (key `beads_snapshot`, version 1):
  - the active counter (or the running routine step), its count, target and rounds;
  - today's total across all counters, as History shows it;
  - the current streak, with `day` and `lastDay`.
- **Sync.** `widgetSyncProvider` (`features/widgets/widget_sync.dart`) watches the counter and history providers and writes the snapshot through `home_widget`:
  - at most once every `kWidgetPushInterval` (2 s) while counting, and at once when the app is hidden or closed;
  - it skips the write when nothing changed;
  - it starts only after onboarding, so it never creates the first counter.
- **Storage.**
  - iOS: the App Group `group.dev.mixin27.beads`, on both Runner and the `BeadsWidget` extension.
  - Android: home_widget's shared preferences.
- **Staleness.** Native code corrects the snapshot when the app hasn't run since the day changed:
  - today's total shows 0 when `day` isn't today;
  - the streak shows only while `lastDay` is today or yesterday.
  iOS also adds a timeline entry at the next midnight.
- **Taps.** A tap opens `beads://counter?id=<counterId>` (iOS adds `homeWidget` for home_widget). `features/widgets/widget_launch.dart` switches to that counter, unless a routine is running, and goes to `/`. Flutter's own deep linking is turned off on both platforms (`FlutterDeepLinkingEnabled`, `flutter_deeplinking_enabled`), so go_router never sees these URIs.
- **Native code.**
  - Android: Jetpack Glance in `android/app/src/main/kotlin/dev/mixin27/beads/widget/`. A small size shows the ring, count and name; the wide size adds today, streak and routine step.
  - iOS: WidgetKit in `ios/BeadsWidget/` (iOS 17+). It offers the small and medium home-screen sizes, plus the Lock Screen circular, rectangular and inline families.
- **Colours** come from Calm tokens. `dart run tool/gen_native_tokens.dart` (in `app/`) writes `res/values*/calm_colors.xml` and `ios/BeadsWidget/CalmColors.swift` from `docs/design-system/tokens.json`. CI fails if they are stale.
- **Strings.** Native widgets can't read ARB, so their few strings live in `res/values/strings.xml` and `WidgetText` in `BeadsWidget.swift`. Keep them in the app's voice.

## Testing

- Unit: round logic, session timing and pause, routine stepping, streaks across midnight and time zones, migrations.
- Widget: counter screen taps, lock mode, view toggle, summaries.
- Manual on device: haptics, keep-awake, force-quit persistence, fast tapping.
