# P2-03: Push, guard and evade

**Create or edit only:** `src/sim/contact.gd`, `src/sim/ball.gd`, `src/sim/match_sim.gd`

**Acceptance tests (locked, read them first):** `tests/test_contact.gd`

## Rule
A carrier survives the first hit (guard breaks). A second hit while guard is broken strips the ball. Anyone without the ball is stunned by one hit.

## Add to `Ball`
`drop(ball, from, dir)`: FREE, `carrier = -1`, `pos = from.pos`, `vel = dir.normalized() * PUSH_BALL_SPEED`, `locked_id = from.id`, `locked_time = DROP_LOCKOUT`

## `class_name Contact`
- `try_evade(s) -> bool`: false if stunned or `evade_cd > 0`. Else `evade_time = max(evade_time, EVADE_TIME)`, `evade_cd = EVADE_COOLDOWN`, true.
- `try_push(attacker, skaters, ball) -> int`:
  1. if attacker stunned or `push_cd > 0`: return -1
  2. `attacker.push_cd = PUSH_COOLDOWN` (a miss costs the cooldown too)
  3. victim = nearest opponent with `evade_time <= 0`, distance <= `PUSH_RANGE * ROLE_PUSH[attacker.role]`, and `attacker.facing.dot(to.normalized()) > PUSH_CONE_DOT`. None: return -1
  4. `dir` = attacker to victim. If victim carries the ball and `guard_time <= 0`: `guard_time = GUARD_RECOVER`, `vel += dir * GUARD_KNOCKBACK`, return id (no stun, no drop)
  5. else `stun_time = PUSH_STUN`, `vel += dir * PUSH_KNOCKBACK`, and if it was carrying, `Ball.drop`. Return id.

## In `MatchSim.step` (after confine, before passes)
First all `do_evade`. Then pushes, iterating ids `0..9` on even ticks and `9..0` on odd ticks; append `{"type": "push", "id", "victim"}` on a hit. Then passes, then `Ball.step`, then pickup.

## Done when

1. `python tools/rr.py check P2-03` prints `PASS P2-03`.
2. Run `python tools/rr.py done P2-03`, then commit.
