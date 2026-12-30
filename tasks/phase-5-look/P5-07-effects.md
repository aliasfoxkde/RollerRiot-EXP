# P5-07: Impact and goal effects

**Create or edit only:** `src/view/effects.gd`

React to `sim.events` right after each step: burst on push, ring on pickup, confetti and a short camera shake on goal, boost trail while `boosting`. Effects free themselves. Add a `reduce_motion` flag that disables shake.

## How to check your work
`godot --path . --resolution 1440x810 res://tools/shot.tscn` writes `shots/shot_*.png`. Open them. If you cannot view images, stop and ask the human.
View code only reads the sim. All earlier tests must still pass.

## Done when

1. `python tools/rr.py check P5-07` prints `PASS P5-07`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P5-07`.
