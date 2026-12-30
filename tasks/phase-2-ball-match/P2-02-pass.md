# P2-02: Passing and interception

**Create or edit only:** `src/sim/ball.gd`, `src/sim/match_sim.gd`

**Acceptance tests (locked, read them first):** `tests/test_pass.gd`

## Add to `Ball`
- `pick_target(passer, skaters, aim: Vector2) -> int`: candidates are non-stunned teammates except the passer. `align = aim.normalized().dot(to.normalized())`. Best = highest `align - dist * 0.01` among those with `align > 0.3`. If none, the nearest candidate. If no candidates, -1.
- `throw_to(ball, passer, target_id) -> bool`: false unless CARRIED by passer and `target_id >= 0` and not the passer. Set FLIGHT, `carrier = -1`, `passer`, `target`, `flight_time = 0`.
- In `step`, FLIGHT: `vel = (target.pos - pos).normalized() * PASS_SPEED`; `pos += vel * dt`; `flight_time += dt`. Then find the nearest skater (not the passer, not stunned) whose reach covers the ball: reach = `CATCH_RADIUS` for the passer's team, `INTERCEPT_RADIUS` for opponents, times `ROLE_CATCH[role]`. If found, `give`. Else if `flight_time >= FLIGHT_TIMEOUT`: FREE and `vel *= 0.3`.

## In `MatchSim.step`
Before `Ball.step`: for each skater whose command has `do_pass` and `stun_time <= 0`:
`aim = cmd.move` if `cmd.move.length() > 0.1` else `s.facing`; pick a target; if `throw_to` succeeds append `{"type": "pass", "id": s.id, "target": t}`.

## Done when

1. `python tools/rr.py check P2-02` prints `PASS P2-02`.
2. Run `python tools/rr.py done P2-02`, then commit.
