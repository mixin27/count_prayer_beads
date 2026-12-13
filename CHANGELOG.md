# Changelog

All notable changes to this project are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## Unreleased

### Added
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

### Fixed
- Tap writes now notify drift watchers of `daily_totals` and `sessions`, so live views of those tables update.
- Storage (drift / SQLite): every tap saves the count and today's total in one transaction; the last counter reopens on launch.
- Documentation: architecture, roadmap, development guide, design system, prototype, decision records.
- GitHub: CI (format, analyze, test, Android build), issue and pull request templates, Dependabot.

### Changed
- CI: jobs run in parallel, Gradle is cached, Android builds arm64 only, docs-only changes are skipped, stale generated code fails the build, least-privilege permissions, actions on their latest majors. Dependabot groups minor updates and keeps majors separate.
