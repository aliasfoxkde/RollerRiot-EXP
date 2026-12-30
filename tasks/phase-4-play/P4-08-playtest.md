# P4-08: Minimap and first human playtest

**Create or edit only:** `src/view/minimap.gd`

## Build
A 150 x 250 `Control` bottom-right drawing the arena outline, both zones, ten dots and the ball with `_draw()`; call `queue_redraw()` each tick. Remember that screen right is sim -x.

## Human checklist (play one full match, keyboard, then gamepad if you have one)
- [ ] W skates away from the camera, D goes to screen right
- [ ] You can always tell which skater you are and who has the ball
- [ ] You can score, and the AI can score against you
- [ ] Nothing overlaps, sticks to walls or freezes
- [ ] Is it any fun? Write what feels wrong in `tasks/playtest-notes.md`. Tune `sim_config.gd` NOW, before art (then regenerate the lock, see README).

## Done when

1. `python tools/rr.py check P4-08` prints `PASS P4-08`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P4-08`.
