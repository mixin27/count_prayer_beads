# Beads

Beads (this repository was started as Count Prayer Beads) is a calm, offline mobile app that replaces the physical bead counter or tally clicker. Tap anywhere to count, eyes closed if you like. It also remembers what a clicker can't: several named counters, timed sessions, multi-step routines, history and streaks.

- **Platforms:** iOS and Android (Flutter)
- **Audience:** universal and neutral; users name their own counters and targets
- **Data:** stays on the device. No account, no network, no ads.

## Repository layout

| Path | What |
| --- | --- |
| [`app/`](app) | The Flutter app |
| [`docs/`](docs) | Product, architecture and design documentation |
| [`design/`](design) | Design sources: Calm design system, screen canvas, clickable prototype |
| [`.github/`](.github) | CI, issue and pull request templates, Dependabot |

## Design

| | |
| --- | --- |
| Design system (Calm) | [docs/design-system](docs/design-system/README.md) · [live page](https://claude.ai/artifact/5rwvSB41NaYzrw7FDedUYY) |
| Screens and app flow | [docs/prototype.md](docs/prototype.md) · [live canvas](https://claude.ai/artifact/NZKfM2yELek4K2j1Em9PTa) |
| Clickable prototype | [docs/prototype.md](docs/prototype.md) · [live page](https://claude.ai/artifact/AvvaqNXQT3pEnq5xEq1h7p) · offline copy: open `design/prototype/index.html` in a browser |

The live pages are private to the project owner until shared.

## Getting started

Requirements: Flutter stable (see `app/.metadata` / CI for the pinned version), Xcode for iOS, Android SDK for Android.

```bash
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # drift code generation
flutter run
```

Common tasks:

```bash
cd app
flutter analyze
flutter test
dart format .
flutter gen-l10n
```

More in [docs/development.md](docs/development.md).

## Documentation

- [Architecture](docs/architecture.md): layers, state, data model, navigation
- [Roadmap](docs/roadmap.md): phases and scope
- [Development](docs/development.md): setup, conventions, release
- [Decisions](docs/decisions): architecture decision records
- [Contributing](CONTRIBUTING.md)
