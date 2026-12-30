# P6-03: Map animations

**Create or edit only:** `src/view/skater_view.gd`

Find the `AnimationPlayer`, print its animation names, and map them to idle, skate, push, stunned, celebrate. Add skate meshes to the foot bones with `BoneAttachment3D`. Missing clips fall back to idle plus the procedural lean.

## Done when

1. `python tools/rr.py check P6-03` prints `PASS P6-03`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P6-03`.
