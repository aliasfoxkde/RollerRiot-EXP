# P5-02: Zones and floor markings

**Create or edit only:** `src/view/arena_view.gd`

- Scoring zones are FLAT: a disc at y=0.01 and two thin rings, radius ZONE_RADIUS. Team 0's target (+y) pink, team 1's (-y) lime. Never a dome or a solid volume (attempt #1 hid skaters inside one).
- Centre line, centre circle, direction arrows toward each target zone.
- A zone ring fills up as `hold` progresses.

## How to check your work
`godot --path . --resolution 1440x810 res://tools/shot.tscn` writes `shots/shot_*.png`. Open them. If you cannot view images, stop and ask the human.
View code only reads the sim. All earlier tests must still pass.

## Done when

1. `python tools/rr.py check P5-02` prints `PASS P5-02`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P5-02`.
