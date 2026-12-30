# P2-01: Pickup and carry

**Create or edit only:** `src/sim/ball.gd`, `src/sim/match_sim.gd`

**Acceptance tests (locked, read them first):** `tests/test_ball.gd`

## `class_name Ball` (static functions)
- `give(ball, s: SkaterState)`: mode CARRIED, `carrier = s.id`, `passer = -1`, `target = -1`, `carry_time = 0`, `vel = 0`, `s.evade_time = max(s.evade_time, CATCH_PROTECT)`
- `try_pickup(ball, skaters) -> int`: only when FREE. Among skaters that are not stunned and are not (`id == locked_id and locked_time > 0`), take the nearest within `PICKUP_RADIUS * ROLE_CATCH[role]`; `give` it and return its id; else return -1.
- `step(ball, skaters, dt)`: first `locked_time = max(0, locked_time - dt)`. Then:
  - CARRIED: `carry_time += dt`; `pos = carrier.pos + carrier.facing * CARRY_DISTANCE`
  - FREE: `pos += vel * dt`; `vel = vel.move_toward(0, FREE_BALL_DRAG * dt)`; `pos = Arena.clamp_point(pos, 0.3)`

## In `MatchSim.step`, after confine
`Ball.step(...)`, then `var picked := Ball.try_pickup(...)`; if `picked != -1` append `{"type": "pickup", "id": picked}`.

## Done when

1. `python tools/rr.py check P2-01` prints `PASS P2-01`.
2. Run `python tools/rr.py done P2-01`, then commit.
