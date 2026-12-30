# P1-05: Boost

**Create or edit only:** `src/sim/movement.gd`

**Acceptance tests (locked, read them first):** `tests/test_move_boost.gd`

## `class_name Movement`, `static func step(s: SkaterState, cmd: PlayerCommand, dt: float) -> void`

After computing `pushing` (and after the stun block):
- `s.boosting = cmd.boost and s.boost > 0 and pushing`
- if boosting: `s.boost = max(0, s.boost - BOOST_DRAIN * dt)`, else `s.boost = min(BOOST_MAX, s.boost + BOOST_RECHARGE * dt)`
- if boosting: `top *= BOOST_SPEED_MULT`, `accel *= BOOST_ACCEL_MULT`

## Done when

1. `python tools/rr.py check P1-05` prints `PASS P1-05`.
2. Run `python tools/rr.py done P1-05`, then commit.
