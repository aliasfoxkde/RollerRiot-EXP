# P5-05: Procedural skating animation

**Create or edit only:** `src/view/skater_view.gd`

Drive the limb pivots from sim state only: skating stride (frequency scales with speed), lean into turns and forward with speed, crouch when boosting, arm thrust on a push event, spin on evade, fall pose while stunned.

## How to check your work
`godot --path . --resolution 1440x810 res://tools/shot.tscn` writes `shots/shot_*.png`. Open them. If you cannot view images, stop and ask the human.
View code only reads the sim. All earlier tests must still pass.

## Done when

1. `python tools/rr.py check P5-05` prints `PASS P5-05`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P5-05`.
