# Changelog

All notable changes to this project are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## Unreleased

Version 1.1.0 (build 2).

### Added
- Widgets: the active counter (or the running routine step) as a ring with its count, plus today's total and the streak on the wider sizes. A tap opens that counter in the app.
  - iOS: small and medium on the home screen; circular, rectangular and inline on the Lock Screen (iOS 17 and later).
  - Android: one resizable home-screen widget with small and wide layouts.
  - The widgets only show counts; counting stays in the app. After midnight they show today as 0 and keep the streak only if it is still alive, even if the app hasn't run.
- Count with volume buttons (Android, Settings → Counting, off by default). While the counter is open, either button adds one, also in lock mode. The volume doesn't change, holding a button counts once, and under a sheet or on another tab the buttons work as usual.
- Native widget colours are generated from the Calm tokens (`tool/gen_native_tokens.dart`), and CI checks they are current.

## 1.0.0 – 2026-12-14

First release on the App Store, Google Play and GitHub.

### Added
- Public repository: MIT license, a README with screenshots, and docs that no longer link to private design pages.
- Release prep: the app is named Beads (`dev.mixin27.beads`), with a bead-ring icon (iOS, Android adaptive and themed), dark launch screens, Android release signing from a git-ignored keystore, and store tools that render framed screenshots and Play graphics. See `docs/release.md`.
- Project setup: Flutter app in `app/`, Calm design system tokens, theme and haptics in Dart.
- Navigation skeleton: full-screen counter plus Counters, History and Settings tabs.
- Counter: tap anywhere to count, ring and bead views, undo, confirmed reset, lock mode (hold to unlock), round-complete bloom, haptics and keep-awake.
- Sessions: the first tap starts a timed session; Finish shows a summary (count, active time, rounds, today's total). Leaving the app pauses the timer and coming back asks "Continue session?". Sessions paused over 12 hours, or left open by a killed app for that long, finish at their last tap. Database schema v2 with a tested migration.
- Design system: `count-lg` and `stat-value` type tokens, StatTile.
- Counters: list with live counts and today totals, New / Edit sheet (name, target 33 / 99 / 100 / 108 / custom, auto-reset, colour), hold-and-drag reorder, swipe or ⋯ to archive or delete (delete asks first; the last counter is kept). The counter name opens "Switch counter"; switching away from a running session saves it.
- Design system: CounterCard.
- History: current and best streak (a run ending yesterday still counts), Today / This week / All time, a month heatmap with arrows back to the first counted month, and finished sessions. Empty state with "Start counting".
- Counter stats (⋯ → Stats): all-time total, today, best day, day streak, last 14 days as bars, and that counter's sessions.
- Design system: StreakBadge, HistoryCalendar, DayBars, RowGroup, ValueRow, EmptyState, SectionLabel.
- Settings: theme (Dark / Light / Auto), counter view (Ring / Beads, also switched from the counter screen), haptics (Off / Light / Strong), sound on tap, keep screen awake, left-handed layout (mirrors the counter controls), and Archived counters with Restore and Delete. Changes apply at once and are saved; settings load before the first frame so the saved theme shows from launch.
- Design system: GroupLabel, SettingRow, CalmSegmented, CalmSwitch.
- Routines: a Counters | Routines switch on the Counters tab; New / Edit routine sheet (name, up to 20 steps with label and target, add and remove steps, start, delete); start from the list, the switcher or the editor. A running routine shows step dots, the step label, "of 33 · next: Gratitude 33", a "step 2 of 3" timer chip and Skip. Reaching a step's target holds it with a three-pulse haptic; the next tap counts on the next step. The last target, Finish or skipping the last step shows a summary with steps done and each step's count. Routine runs survive a restart and ask "Continue session?". Routine taps count toward History's days and streaks; routine sessions are listed by name. Database schema v3 with a tested migration.
- Design system: SegmentTabs.
- Onboarding: three cards on first launch (a quiet place to count, tap anywhere with eyes closed, then the first counter's name and target), with Skip and step dots. Finishing creates the counter and opens it; skipping opens a default counter. Settings → Replay onboarding shows it again and switches to the counter it creates. Installs that already have counters skip it.
- Design system: TargetChip (shared by the counter editor and onboarding).

### Fixed
- Screen readers hear the step's count during a routine, not the counter's own count.
- Android: the back button on Counters, History or Settings returns to the counter instead of closing the app.
- Editing or removing the active counter no longer pauses a running session and asks to continue.
- Tap writes now notify drift watchers of `daily_totals` and `sessions`, so live views of those tables update.
- Storage (drift / SQLite): every tap saves the count and today's total in one transaction; the last counter reopens on launch.
- Documentation: architecture, roadmap, development guide, design system, prototype, decision records.
- GitHub: CI (format, analyze, test, Android build), issue and pull request templates, Dependabot.

### Changed
- CI: jobs run in parallel, Gradle is cached, Android builds arm64 only, docs-only changes are skipped, stale generated code fails the build, least-privilege permissions, actions on their latest majors. Dependabot groups minor updates and keeps majors separate.
