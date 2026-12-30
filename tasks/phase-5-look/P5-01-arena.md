# P5-01: Arena shell

**Create or edit only:** `src/view/arena_view.gd`

- Floor mesh with the rounded-rectangle outline from `SimConfig` (HALF_WIDTH, HALF_LENGTH, CORNER_RADIUS), color `#34343C`.
- Wall 1.2 m high following exactly that outline, color `#101116` with a `#F4F0E8` top stripe.
- Nothing taller than the wall between the camera and the floor.

## How to check your work
`godot --path . --resolution 1440x810 res://tools/shot.tscn` writes `shots/shot_*.png`. Open them. If you cannot view images, stop and ask the human.
View code only reads the sim. All earlier tests must still pass.

## Done when

1. `python tools/rr.py check P5-01` prints `PASS P5-01`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P5-01`.
