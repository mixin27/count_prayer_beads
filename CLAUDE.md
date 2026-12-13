# Count Prayer Beads: notes for coding agents

- The Flutter app lives in `app/`. Run every Flutter/Dart command from there.
- Material comes from the `material_ui` package (`import 'package:material_ui/material_ui.dart';`), not `package:flutter/material.dart`.
- Read `docs/architecture.md` before adding features, and `docs/design-system/README.md` before touching UI.
- Use Calm tokens (`context.calm`, `CalmText`, `CalmSpace`, `CalmRadius`, `CalmDuration`, `CalmHaptics`); never hard-code colours, sizes or durations that have a token.
- Every tap must be persisted immediately; never keep the live count only in memory.
- User-facing strings go in `app/lib/l10n/app_en.arb`. Voice: short, warm, sentence case, no exclamation marks, no religious terms in UI copy.
- Before finishing: `dart format .`, `flutter analyze`, `flutter test` in `app/`.
- Design sources in `design/` are reference material; the screens and prototype define expected behaviour (`docs/prototype.md` lists the acceptance flows).
