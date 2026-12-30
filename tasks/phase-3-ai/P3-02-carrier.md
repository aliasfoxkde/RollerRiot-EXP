# P3-02: Ball carrier

**Create or edit only:** `src/ai/team_ai.gd`

**Acceptance tests (locked, read them first):** `tests/test_ai_carrier.gd`

## Rules for all AI code
- `TeamAI` has no fields. It reads the sim and returns `{id: PlayerCommand}` for all 10. It never writes to the sim.
- No random numbers in the AI.
- `attack = 1.0` for team 0, `-1.0` for team 1. `goal = Arena.zone_center(team)`, `own = Arena.zone_center(1 - team)`.
- `holder = ball.carrier`, or -1 while the ball is in FLIGHT.

## Command for your own team's carrier `c`
- `foe` = nearest opponent, `foe_dist`.
- `dir = (goal - c.pos).normalized()`; for every opponent closer than 5 m add `away.normalized() * (5 - d) / 5 * 1.4`.
- If `Arena.in_zone(c.pos, c.team)`: `spot = goal + (goal - foe.pos).limit_length(2.5)`; `cmd = _go(c, spot)`; `cmd.brake = c.pos.distance_to(goal) > 3 and c.vel.dot(c.pos - goal) > 0`
- Else: `move = dir.normalized()`; `boost = foe_dist < 4 and c.boost > 30`; `brake = c.pos.distance_to(goal) < 7 and c.vel.length() > 8`
- `do_evade = foe_dist < PUSH_RANGE + 0.6 and foe.push_cd <= 0`
- Pass only when NOT in the zone, `ball.carry_time >= AI_MIN_CARRY` and `foe_dist < 3`: among non-stunned teammates choose the one with the largest distance to their nearest opponent, requiring it to exceed `foe_dist + 2` and a clear lane (no opponent within 1.4 m of the segment; use `Geometry2D.get_closest_point_to_segment`). If found: `do_pass = true`, `move` toward that teammate.

## Done when

1. `python tools/rr.py check P3-02` prints `PASS P3-02`.
2. Run `python tools/rr.py done P3-02`, then commit.
