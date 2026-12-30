# P3-01: Helpers and loose-ball behaviour

**Create or edit only:** `src/ai/team_ai.gd`

**Acceptance tests (locked, read them first):** `tests/test_ai_free.gd`

## Rules for all AI code
- `TeamAI` has no fields. It reads the sim and returns `{id: PlayerCommand}` for all 10. It never writes to the sim.
- No random numbers in the AI.
- `attack = 1.0` for team 0, `-1.0` for team 1. `goal = Arena.zone_center(team)`, `own = Arena.zone_center(1 - team)`.
- `holder = ball.carrier`, or -1 while the ball is in FLIGHT.

## Helpers
- `_go(s, target, ram := false)`: `to = Arena.clamp_point(target, SKATER_RADIUS) - s.pos`. If ram: `move = to.normalized()`. Elif `to.length() < 1`: `brake = s.vel.length() > 2`. Else `move = to.normalized() * min(1, to.length() / 4)`.
- `_nearest(p, list)`: closest skater to p.
- `_by_distance(list, p)`: a sorted copy by `dist + (100 if stunned) + id * 0.0001`.

## When nobody holds the ball (do each team separately)
- `aim = ball.pos + ball.vel * 0.25`; in FLIGHT use `target.pos.lerp(ball.pos, 0.3)`.
- Sort own team by distance to `aim`. First: `_go(aim, ram=true)`. The other four take, in order: `aim + (0, -6*attack)`, `(-9, aim.y)`, `(9, aim.y)`, `own.lerp(aim, 0.35)`.
- When a team or the opponent holds the ball, return idle commands for now.

## Done when

1. `python tools/rr.py check P3-01` prints `PASS P3-01`.
2. Run `python tools/rr.py done P3-01`, then commit.
