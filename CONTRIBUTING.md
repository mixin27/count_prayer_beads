# Contributing

Thanks for helping. Before you start:

1. Read [docs/architecture.md](docs/architecture.md) and the [Calm design system](docs/design-system/README.md).
2. Set up the app with [docs/development.md](docs/development.md).
3. For anything bigger than a small fix, open an issue first so we can agree on the approach.

## Pull requests

- Branch from `main` (`feat/…`, `fix/…`, `chore/…`, `docs/…`), use Conventional Commit messages.
- Keep each PR to one change. Include screenshots or a short screen recording for UI changes, in dark and light.
- Run `dart format .`, `flutter analyze` and `flutter test` in `app/` before pushing; CI runs the same.
- New user-facing text goes in `app/lib/l10n/app_en.arb`.
- Update `CHANGELOG.md` under "Unreleased".

## Design changes

Change the design system first (tokens, guidelines), then the app. Token edits update both `docs/design-system/tokens.json` and `app/lib/design_system/tokens.dart` in the same PR.
