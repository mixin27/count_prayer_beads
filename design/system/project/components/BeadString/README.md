# BeadString

The alternative counter view: a string of beads that slides one bead per tap, like the real thing. Users switch between ring and beads with the view toggle.

- Show 9 beads: done beads `accent`, the current bead `accent` and scaled 1.35, upcoming beads `surface-raised` with a `divider` rim, on a 2px `divider` string.
- Each tap slides the string left by one bead (`duration-move`). The count still shows above in `count-display`.
- Reduced motion: beads fade in place instead of sliding.
