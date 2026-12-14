# Screens, flow and prototype

Three design deliverables were approved before building (Phase 0).

| Deliverable | Source in repo |
| --- | --- |
| Calm design system | [`design/system/project/`](../design/system/project) |
| Screens canvas + app flow diagram | [`design/screens/project/`](../design/screens/project) (`*.dc.html`, `canvas.json`; the flow is in `Flow.dc.html`) |
| Clickable prototype | [`design/prototype/index.html`](../design/prototype/index.html): open it in any browser; it works offline except the font |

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
