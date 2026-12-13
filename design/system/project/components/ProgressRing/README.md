# ProgressRing

The counter's default view: the live count inside a ring that fills toward the target. Tap anywhere on the screen to count; in this preview, click the ring.

- Ring stroke 10px: track `surface-raised`, progress `accent`, round cap.
- Count in `count-display` (`count-md` scale on small widgets), `text-primary`, tabular figures. A `caption` line under it shows "of 33 · round 2".
- Each tap: the count ticks (`duration-tick`), the ring fills (`duration-move`). At the target, bloom and the target-reached haptic.
- The consumer provides `count`, `target`, `rounds`.
