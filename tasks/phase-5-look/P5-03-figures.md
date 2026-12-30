# P5-03: Skater figures

**Create or edit only:** `src/view/skater_view.gd`, `src/view/world_view.gd`

- Build each skater from primitives under one `Skater%d` node: pelvis, torso, head, helmet, two upper and two lower legs, two arms, two skates with 4 wheels each. About 1.8 m tall.
- Each limb has its own pivot Node3D at the joint.
- Team color on torso and helmet. Roles differ in silhouette: Enforcer wide shoulders, Jammer slim with a star helmet, Blocker tall pads, Playmaker visor, Flex plain.

## How to check your work
`godot --path . --resolution 1440x810 res://tools/shot.tscn` writes `shots/shot_*.png`. Open them. If you cannot view images, stop and ask the human.
View code only reads the sim. All earlier tests must still pass.

## Done when

1. `python tools/rr.py check P5-03` prints `PASS P5-03`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P5-03`.
