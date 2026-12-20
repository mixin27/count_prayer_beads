<div align="center">

![Beads: a quiet counter. Tap anywhere, eyes closed.](docs/images/banner.png)

**A calm, offline tally counter for iPhone and Android.**
The whole screen is the button: count without looking, and never lose your place.

[![CI](https://github.com/mixin27/count_prayer_beads/actions/workflows/ci.yml/badge.svg)](https://github.com/mixin27/count_prayer_beads/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20Android-lightgrey)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

</div>

## Why

People count repetitions on a string of beads or a ring clicker: recitations, breaths, reps, often with their eyes closed. Those counters do one thing well and forget everything else. Beads keeps the one thing, a big target you can tap without looking and a haptic tick you can feel, and adds what a clicker can't: several counters, rounds, timed sessions, routines, and a history that survives anything.

No account, no ads, no analytics, and no network access: the Android release build doesn't even request the internet permission. Everything stays on the phone.

## Screenshots

| Ring | Beads | Routine | Summary |
| :---: | :---: | :---: | :---: |
| <img src="docs/images/screenshots/01-counter.png" width="200" alt="Counter with a progress ring at 27 of 33"> | <img src="docs/images/screenshots/02-beads.png" width="200" alt="Counter as a string of beads"> | <img src="docs/images/screenshots/03-routine.png" width="200" alt="A routine on step 2 of 3"> | <img src="docs/images/screenshots/05-summary.png" width="200" alt="Routine complete: 100 counted, 3 of 3 steps"> |

| History | Counters | Light theme |
| :---: | :---: | :---: |
| <img src="docs/images/screenshots/04-history.png" width="200" alt="History with a 12-day streak and a month calendar"> | <img src="docs/images/screenshots/06-counters.png" width="200" alt="List of counters with targets"> | <img src="docs/images/screenshots/07-light.png" width="200" alt="Counter in the light theme"> |

<p align="center"><img src="docs/images/screenshots/08-widgets.png" width="620" alt="Home-screen widget in light and dark: 21 of 33, today 16, a 1-day streak"></p>

## What it does

- **Count without looking.** Tap anywhere; a light tick on each count, a stronger pulse at the target. Undo, a confirmed reset, and a lock that keeps the edge controls out of the way while taps still count.
- **Ring or beads.** A progress ring or a string of beads that slides one bead per tap. Targets of 33, 99, 100, 108 or anything up to 100,000; rounds restart on their own or keep counting.
- **Sessions.** A session starts on the first tap, with no Start button to find. Finish shows the count, rounds and active time. Leaving the app pauses it.
- **Routines.** Several targets in order, like 33, 33 and 34, counted as one session with a cue at each step.
- **History.** Streaks, a month calendar, every session, and a 14-day chart per counter.
- **Widgets.** Your counter, today's total and your streak on the home screen, and on the iPhone Lock Screen. A tap opens that counter.
- **Volume buttons.** On Android, either button can count while the counter is open, so you can count without looking at the screen.
- **Calm by design.** Dark and light themes from one token set, reduced-motion support, 44 pt touch targets, screen-reader labels, a left-handed layout.

## How it's built

| Area | Choice |
| --- | --- |
| App | Flutter (Dart 3), one codebase for iOS and Android |
| State | Riverpod 3 notifiers and stream providers |
| Navigation | go_router with a stateful shell for the tabs |
| Storage | Drift on SQLite, hand-written migrations with tests |
| UI | "Calm", a small token-based design system (colour, type, spacing, motion, haptics) |
| i18n | gen-l10n with ARB files (English for now) |
| CI | GitHub Actions: format, analyze, test, generated-code check, Android build |

A few things worth a look if you're reading the code:

- **Taps are never only in memory.** Each tap writes the counter's state and the day's total in one SQLite transaction, through a queue that keeps taps in order at full speed ([`app/lib/data/`](app/lib/data)).
- **Sessions survive being killed.** An open session is restored paused on the next launch and the app asks whether to continue; one left for over 12 hours finishes at its last tap ([`counter_controller.dart`](app/lib/features/counter/counter_controller.dart)).
- **Routines are plain Dart.** A routine run is an immutable value with no Flutter or database inside, so its rules are unit-tested directly ([`routine_run.dart`](app/lib/features/routines/domain/routine_run.dart)).
- **Haptics are design tokens.** Tick, undo, target, step and reset patterns live in the design system next to colours and motion ([`haptics.dart`](app/lib/design_system/haptics.dart)).

```text
app/lib/
├── app/             # App, router, bottom-nav shell
├── design_system/   # Calm tokens, theme, haptics, shared widgets
├── data/            # Drift database, migrations, repositories
├── features/        # counter, counters, sessions, routines, history, settings, onboarding
└── l10n/            # ARB strings and generated localizations
```

## Run it

You need Flutter stable (CI pins the exact version in [`.github/workflows/ci.yml`](.github/workflows/ci.yml)), plus Xcode for iOS or the Android SDK for Android.

```bash
cd app
flutter pub get
flutter run
```

The generated Drift code is committed. After changing a table or query, regenerate it:

```bash
cd app
dart run build_runner build --delete-conflicting-outputs
```

Before pushing, run what CI runs:

```bash
cd app
dart format .
flutter analyze
flutter test
```

Release builds without a signing key fall back to debug signing, so `flutter build apk --release` works out of the box. Store signing and listing steps are in [docs/release.md](docs/release.md).

## Repository

| Path | What |
| --- | --- |
| [`app/`](app) | The Flutter app, its tests, and tools for the icon and store images |
| [`docs/`](docs) | [Architecture](docs/architecture.md), [design system](docs/design-system/README.md), [development](docs/development.md), [release](docs/release.md), [roadmap](docs/roadmap.md), [decisions](docs/decisions) |
| [`design/`](design) | Design sources: the Calm system, screen canvas and a clickable prototype (open `design/prototype/index.html` in a browser) |
| [`.github/`](.github) | CI, issue and pull request templates, Dependabot |

## Contributing

Issues and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) first; for anything bigger than a small fix, open an issue to agree on the approach.

## Privacy

Beads stores everything in a database on the device and never makes a network request. See the [privacy policy](https://kyawzayartun.com/apps/beads/privacy).

## License

[MIT](LICENSE) © 2026 Kyaw Zayar Tun
