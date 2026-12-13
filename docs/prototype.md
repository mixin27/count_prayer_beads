# Screens, flow and prototype

Three design deliverables were approved before building (Phase 0).

| Deliverable | Live page | Source in repo |
| --- | --- | --- |
| Calm design system | https://claude.ai/artifact/5rwvSB41NaYzrw7FDedUYY | `design/system/project/` |
| Screens canvas + app flow diagram | https://claude.ai/artifact/NZKfM2yELek4K2j1Em9PTa | `design/screens/project/` (`*.dc.html`, `canvas.json`) |
| Clickable prototype | https://claude.ai/artifact/AvvaqNXQT3pEnq5xEq1h7p | `design/prototype/index.html` (open it in any browser, works offline except the font) |

The live pages are private to the owner until shared from claude.ai.

## Screens (canvas, dark + light)

- **Onboarding:** welcome, tap anywhere, first counter.
- **Counting:** counter ring view, bead view, target reached, lock mode, counter switcher, reset confirmation.
- **Sessions and routines:** session running, "Continue session?", session summary, routines list, routine editor, routine running, step complete, routine summary.
- **Manage and review:** counters list, create / edit counter, history, counter stats, settings, empty history.
- **Light theme:** counter, counters, history, settings.

## Flows to verify in the app (from the prototype)

1. **First launch:** welcome → tap anywhere → name first counter → count.
2. **Count a session:** first tap starts the timer → count past the target (bloom + haptic) → Finish → summary → saved to History.
3. **Run a routine:** Breathe 33 → Gratitude 33 → Peace 34, each target advances, last ends with a per-step summary. Skip jumps ahead.
4. **Interrupt and resume:** start a session → leave the app → return → "Continue session?" → Continue or Finish.
5. **Lock mode:** lock → taps still count, edge controls disabled → hold the lock to unlock.
6. **Make a routine:** Routines tab → New → edit steps → Save → play.

These flows are the acceptance checklist for Phase 1.
