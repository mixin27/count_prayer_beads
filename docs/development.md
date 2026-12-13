# Development

## Setup

1. Install Flutter stable (`flutter upgrade`), Xcode, and the Android SDK. Check with `flutter doctor`.
2. `cd app && flutter pub get`
3. Generate code: `dart run build_runner build --delete-conflicting-outputs` (drift). Use `watch` instead of `build` while editing tables.
4. Generate translations: `flutter gen-l10n` (also runs on `flutter run`).
5. `flutter run` on a simulator or device. Test haptics on a real phone: simulators don't vibrate.

## Conventions

- **Formatting:** `dart format .` (CI fails on unformatted code).
- **Lints:** `flutter analyze` must be clean.
- **Design tokens:** never hard-code colours, sizes or durations that have a Calm token. See [design-system/README.md](design-system/README.md#in-flutter).
- **Copy:** all user-facing strings go in `app/lib/l10n/app_en.arb`. Voice: short, warm, sentence case, no exclamation marks.
- **Logic:** keep counting, session, routine and streak logic in pure Dart under `features/*/domain/` with unit tests.
- **Generated files** (`*.g.dart`, `lib/l10n/gen/`) are committed so the app builds without running generators first.

## Branches and commits

- `main` is always releasable. Work on `feat/…`, `fix/…`, `chore/…`, `docs/…` branches and open a pull request.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/): `feat(counter): add lock mode`.
- CI must pass before merging. Two jobs run in parallel:
  - **Format, analyze, test:** also fails if generated files (l10n, drift) are stale.
  - **Android build:** an arm64 debug APK, with Gradle cached from `main`.
- CI skips changes that only touch `docs/`, `design/` or Markdown files.
- The Flutter version CI uses is `FLUTTER_VERSION` in `.github/workflows/ci.yml`; bump it together with your local Flutter.

## Releases

- Version in `app/pubspec.yaml` (`x.y.z+build`). Record changes in [CHANGELOG.md](../CHANGELOG.md).
- iOS: archive in Xcode → TestFlight. Android: `flutter build appbundle` → Play internal testing.
- Store privacy answers: no data collected, no tracking.
