# Roadmap

## Phase 0: Design (done)
Calm design system, screen designs (dark + light), app flow, clickable prototype. See [prototype.md](prototype.md).

## Phase 1: MVP, v1.0
- Counter: full-screen tap surface, ring and bead views, undo, reset (confirmed), lock mode, debounce, keep screen awake.
- Haptics per the Calm vocabulary, strength setting.
- Multiple named counters with targets, auto-reset and colours.
- Sessions: start on first tap, timer, Finish → summary, auto-pause on leaving the app, "Continue session?".
- Routines: step sequences, auto-advance, skip, combined summary, editor.
- History: daily totals, sessions list, streaks, calendar, per-counter stats.
- Settings: theme, default view, haptics, sound, keep awake, left-handed layout.
- Onboarding: three cards and first counter.
- English, i18n-ready. Store release: TestFlight and Play internal testing, then both stores. Privacy label: no data collected.

## Phase 2: Widgets and watch, v1.x
- v1.1 (done): home and Lock Screen widgets (WidgetKit, Android Glance) via `home_widget`; volume-button counting on Android only (iOS has no public API for it).
- Next: Apple Watch and Wear OS apps that sync counts with the phone.

## Phase 3: Business, later
- One-time "Pro" unlock, no ads: accent themes, backup / export, cloud backup, extra widget styles.
- In-app purchase through RevenueCat or `in_app_purchase`. Opt-in analytics only.

## Open items
- Languages after English.
- iPad: keep the phone layout, add a wider one, or ship iPhone-only.

Settled: the app is Beads (`dev.mixin27.beads`) with the bead-ring icon, and the repository is MIT-licensed.
