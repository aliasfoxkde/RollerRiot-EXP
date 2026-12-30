# P5-04: Cel shading and outlines

**Create or edit only:** `src/view/toon.gdshader`, `src/view/outline.gdshader`

- Spatial shader with 3 light bands in `light()`; no smooth gradients.
- Outline: inverted hull as `next_pass` (`render_mode cull_front, unshaded`; push VERTEX along NORMAL by 0.025), color `#101116`.
- Test on one skater first. The project uses the Compatibility renderer: do not use depth or normal screen textures.

## How to check your work
`godot --path . --resolution 1440x810 res://tools/shot.tscn` writes `shots/shot_*.png`. Open them. If you cannot view images, stop and ask the human.
View code only reads the sim. All earlier tests must still pass.

## Done when

1. `python tools/rr.py check P5-04` prints `PASS P5-04`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P5-04`.
