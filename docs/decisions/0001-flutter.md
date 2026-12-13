# 0001: Flutter for iOS and Android

- **Status:** accepted
- **Date:** 2026-12-13

## Context
One small team needs one codebase for iOS and Android with a custom design system (Calm) that looks identical on both, smooth custom animation (ring fill, bead slide, bloom) and good haptics. The owner knows Flutter best.

## Decision
Build the app in Flutter (stable channel), Material via `material_ui` themed entirely by Calm tokens. Widgets and watch apps (Phase 2) are native targets (Swift / Kotlin) added alongside.

## Consequences
- Pixel-identical UI on both platforms; one set of widget tests.
- No over-the-air updates; fixes ship through the stores.
- Widgets and watch apps need native code regardless of the framework.
