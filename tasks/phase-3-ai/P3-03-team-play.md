# P3-03: Support and defence

**Create or edit only:** `src/ai/team_ai.gd`

**Acceptance tests (locked, read them first):** `tests/test_ai_team.gd`

## Rules for all AI code
- `TeamAI` has no fields. It reads the sim and returns `{id: PlayerCommand}` for all 10. It never writes to the sim.
- No random numbers in the AI.
- `attack = 1.0` for team 0, `-1.0` for team 1. `goal = Arena.zone_center(team)`, `own = Arena.zone_center(1 - team)`.
- `holder = ball.carrier`, or -1 while the ball is in FLIGHT.

## Your team holds the ball: the four others, in id order
Slots: `goal + (-8, -3*attack)`, `goal + (8, -3*attack)`, `c.pos.lerp(nearest_opponent_of_c.pos, 0.6)` (screen), `c.pos + (0, -7*attack)`.
Each does `_go(slot)`. ANY of them with an opponent within `PUSH_RANGE` also sets `do_push`.

## The opponent holds the ball (carrier `c`)
Sort own team by distance to `c.pos`.
- #0 chaser: `_go(c.pos + c.vel * 0.25, ram=true)`; `boost = s.boost > 40 and distance > 5`; `do_push` if within `PUSH_RANGE` and `c.evade_time <= 0`. **Only the chaser pushes.**
- #1 cover: `_go(c.pos.lerp(Arena.zone_center(c.team), 0.35))`
- #2-4: `own + (-4, 0)`, `own + (4, 0)`, `own + (0, 7*attack)`

## Done when

1. `python tools/rr.py check P3-03` prints `PASS P3-03`.
2. Run `python tools/rr.py done P3-03`, then commit.
