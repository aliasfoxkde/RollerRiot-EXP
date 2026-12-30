# P4-03: Skater and ball nodes

**Create or edit only:** `src/view/main.gd`, `src/view/world_view.gd`

**Acceptance tests (locked, read them first):** `tests/test_view_nodes.gd`

## Goal
Show the sim with simple shapes.
- 10 nodes named `Skater0`..`Skater9`, direct or indirect children of Main: a capsule (height 1.8, radius 0.45) plus a small box in front showing facing. Team 0 `#FF2E91`, team 1 `#B7F52B`. A `Label3D` with the role's first letter. A flat ring under `human_id`.
- A node named `Ball`: sphere radius 0.35, at y 0.4, color `#36D9F2`.
- A floor plane 30 x 50 and a `DirectionalLight3D`.
- A `WorldEnvironment` with a solid background color `#5FB4F0` and ambient light from color (white, energy 0.6). Without ambient light the shaded side of every skater is pure black.
- Role labels: `billboard = BaseMaterial3D.BILLBOARD_ENABLED`, `font_size = 96`, `pixel_size = 0.006`, `outline_size = 24`, 2.4 m above the floor.
- Both scoring zones as flat unshaded discs at y = 0.01, radius `ZONE_RADIUS`, centred on `Arena.zone_center(team)`: team 0's target pink, team 1's lime, alpha 0.35. Plus a thin white centre line. Without these the human cannot see where to score.
- Set names with `node.name = "Skater%d" % i` BEFORE `add_child`.
- Each physics tick set `position = Vector3(sim.pos.x, 0, sim.pos.y)`.

`world_view.gd` owns these nodes and has `update(sim, human_id)`. `main.gd` calls it after `sim.step`.

## Done when

1. `python tools/rr.py check P4-03` prints `PASS P4-03`.
2. Run `python tools/rr.py done P4-03`, then commit.
