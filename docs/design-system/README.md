# Calm

Calm is the design system for the prayer bead counter app. It is built for one moment: someone counting quietly, often with eyes closed, sometimes in the dark. Everything in it serves that moment: one hue, big numbers, flat surfaces, gentle motion and feedback you can feel.

## Principles

1. **Eyes-free first.** The counter screen is one big tap surface. Feedback comes through the hand (haptics) before the eye.
2. **One hue.** `accent` (a soft sage-teal) is the only colour. It marks progress and the one primary action per view. Everything else is neutral.
3. **Dark by default.** The `dark` theme is the first theme and the default. `light` follows the system setting when the user picks it.
4. **Flat and tonal.** Depth comes from `bg` → `surface` → `surface-raised`, not shadows. `shadow-sheet` is used only for sheets and dialogs.
5. **Universal.** No religious symbols, scripts or tradition-specific wording in the UI. Users name their own counters.

## Voice

- Short, warm, plain. "Tap anywhere to count." "Round complete."
- Sentence case everywhere. No exclamation marks, no emoji, no urgency.
- Never judge: a broken streak reads "Start again today", never "You missed a day".

## Colour

| Token | Use |
| --- | --- |
| `bg` | App background, the counter tap surface |
| `surface` / `surface-raised` | Cards, rows, sheets / pressed, inputs, ring track |
| `divider` | Hairlines, unfilled beads |
| `text-primary` / `text-secondary` / `text-muted` | Count & titles / names & labels / captions |
| `accent` / `accent-soft` / `on-accent` | Progress & primary / tints / text on accent |
| `success`, `danger` | Round complete / reset and delete only |

All text tokens pass 4.5:1 on `bg` and `surface` in both themes. `accent` is not used for body text in light mode below 14px.

## Typography

One family, **Manrope** (Google Fonts), with tabular numerals (`font-feature-settings: "tnum"`) for every count, so digits don't jump as they change.

- `count-display` 112/300: the live count. It shrinks to 88px after 5 digits.
- `count-md` 48/300: counts on cards, stats and widgets.
- `title-lg`, `title`, `body`, `label`, `caption` for everything else.

## Spacing & shape

A 4-pt grid: `space-1` 4 … `space-12` 48. Screen side margins are `space-4`. Radii: `radius-sm` 8 (chips), `radius-md` 16 (cards, buttons), `radius-lg` 28 (sheets), `radius-full` (beads, icon buttons, badges). The bead is the system's motif: circles and pills recur everywhere.

## Motion

- **Tick** (`duration-tick` 120ms): the count scales 1 → 1.04 → 1 on each tap.
- **Move** (`duration-move` 240ms): ring fill, bead slide, sheet open. Easing: ease-out (cubic 0.2, 0, 0, 1).
- **Bloom** (`duration-bloom` 600ms): when a target is reached, a soft `accent-soft` circle expands from the ring and fades.
- **Reduced motion:** tick and bloom become an instant colour change; the bead slide becomes a fade.

## Haptics

Haptics are part of the system, as important as colour:

| Event | Pattern (Flutter) |
| --- | --- |
| Count +1 | `HapticFeedback.lightImpact` |
| Undo −1 | two soft `selectionClick` 80ms apart |
| Target reached | `mediumImpact`, 120ms, `heavyImpact` |
| Reset confirmed | `heavyImpact` |
| Lock toggled | `selectionClick` |

Strength is user-adjustable (off / light / strong) in Settings.

## Iconography

Rounded, 1.75px stroke, 24px grid (e.g. Lucide or Material Symbols Rounded, outlined). Icons sit in 44px `IconButton`s, `text-secondary` at rest.

## Components

`ProgressRing` (with the count), `BeadString`, `TargetChip`, `CounterCard`, `Button`, `IconButton`, `BottomSheet`, `ConfirmDialog`, `ToggleRow`, `StatTile`, `StreakBadge`, `HistoryCalendar`, `EmptyState`, `LockIndicator`. Each has guidelines and a live preview. In Flutter, tokens map 1:1 to `ThemeData` plus a `ThemeExtension<CalmTokens>`.

## Sources and live pages

- **Live design system page:** https://claude.ai/artifact/5rwvSB41NaYzrw7FDedUYY (private to the owner; components have live previews)
- **Token source of truth:** [`tokens.json`](tokens.json) in this folder. The editable source of the whole system is in [`/design/system/project`](../../design/system/project).

## In Flutter

| Calm | Flutter |
| --- | --- |
| Colour tokens | `CalmColors.dark` / `CalmColors.light` in `app/lib/design_system/tokens.dart`; read in widgets with `context.calm.accent` |
| Theme | `buildCalmTheme(Brightness)` in `app/lib/design_system/theme.dart` (`ThemeData` + `ThemeExtension<CalmTokens>`) |
| Type scale | `CalmText.countDisplay`, `countMd`, `titleLg`, `title`, `body`, `label`, `caption` (counts use tabular figures) |
| Spacing / radius / motion | `CalmSpace`, `CalmRadius`, `CalmDuration` |
| Haptics | `CalmHaptics` in `app/lib/design_system/haptics.dart` |

**Rule:** widgets never hard-code a colour, size or duration that has a token. When a token changes, change `tokens.json` and `tokens.dart` in the same commit.
