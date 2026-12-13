# Changelog

All notable changes to this project are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## Unreleased

### Added
- Project setup: Flutter app in `app/`, Calm design system tokens, theme and haptics in Dart.
- Navigation skeleton: full-screen counter plus Counters, History and Settings tabs.
- Counter: tap anywhere to count, ring and bead views, undo, confirmed reset, lock mode (hold to unlock), round-complete bloom, haptics and keep-awake.
- Storage (drift / SQLite): every tap saves the count and today's total in one transaction; the last counter reopens on launch.
- Documentation: architecture, roadmap, development guide, design system, prototype, decision records.
- GitHub: CI (format, analyze, test, Android build), issue and pull request templates, Dependabot.

### Changed
- CI: jobs run in parallel, Gradle is cached, Android builds arm64 only, docs-only changes are skipped, stale generated code fails the build, least-privilege permissions, actions on their latest majors. Dependabot groups minor updates and keeps majors separate.
