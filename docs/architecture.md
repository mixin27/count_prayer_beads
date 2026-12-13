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
  main.dart            ProviderScope + app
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
| `sessions` | id, counter_id?, routine_id?, started_at, last_tap_at, ended_at?, active_ms, total_count, rounds, status (active / paused / finished) |
| `session_steps` | session_id, step_index, label, target, count |
| `routines` | id, name, sort_order, archived |
| `routine_steps` | routine_id, idx, label, target, counter_id? |
| `settings` | key, value |

Migrations are versioned with drift's schema tools from v1 onward.

## Sessions and routines

- A **session** starts on the first tap. Leaving the app (`AppLifecycleState.paused`) pauses its timer; on resume the app shows "Continue session?". A session paused for more than 12 hours is finished at its last tap.
- A **routine** is an ordered list of steps (label + target, optionally a counter). Reaching a step's target plays the step haptic and moves to the next step; the last step finishes the session with a combined summary.

## Navigation

- `/`: the counter, full screen, no bottom nav. It opens on launch at the last active counter.
- `/counters`, `/history`, `/settings`: tabs of a `StatefulShellRoute` with the bottom nav. "Count" in the nav returns to `/`.
- Sheets (switcher, edit counter, edit routine, summaries) are modal bottom sheets, not routes.

See the flow diagram on the [screens canvas](https://claude.ai/artifact/NZKfM2yELek4K2j1Em9PTa) (App flow page).

## Testing

- Unit: round logic, session timing and pause, routine stepping, streaks across midnight and time zones, migrations.
- Widget: counter screen taps, lock mode, view toggle, summaries.
- Manual on device: haptics, keep-awake, force-quit persistence, fast tapping.
