# P5-08: Sound

**Create or edit only:** `src/view/audio.gd`

- Use `AudioStreamPlayer`. It has NO position property; do not set one (attempt #1 logged over 1,000 errors this way).
- Generate or load: push, pickup, pass, goal, whistle, crowd loop. Play them from `sim.events`.
- Volumes are set once from settings. Run a full match and confirm the console shows no errors.

## How to check your work
`godot --path . --resolution 1440x810 res://tools/shot.tscn` writes `shots/shot_*.png`. Open them. If you cannot view images, stop and ask the human.
View code only reads the sim. All earlier tests must still pass.

## Done when

1. `python tools/rr.py check P5-08` prints `PASS P5-08`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P5-08`.
