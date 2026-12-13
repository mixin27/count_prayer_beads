# IconButton

The round 44px controls at the edges of the counter screen: undo, reset, lock, view toggle, menu.

- Transparent at rest, `text-secondary` icon; `filled` uses `surface-raised`; `on` (e.g. lock active) uses `accent-soft` / `accent`.
- Always has an accessible label. Disabled (in lock mode) at 35% opacity.
- Keep them at the screen edges so the centre stays a pure tap surface.
