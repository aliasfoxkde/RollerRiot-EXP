# P1-04: Carving and stun

**Create or edit only:** `src/sim/movement.gd`

**Acceptance tests (locked, read them first):** `tests/test_move_carve.gd`

## `class_name Movement`, `static func step(s: SkaterState, cmd: PlayerCommand, dt: float) -> void`

Add to the existing function:
- **Timers first**, before anything else: reduce `push_cd, evade_cd, evade_time, guard_time` by `dt`, never below 0.
- **Stun next:** if `s.stun_time > 0`: reduce it by dt (not below 0), `boosting = false`, `s.vel *= max(0, 1 - STUN_DRAG * dt)`, `s.pos += s.vel * dt`, **return**.
- **Carving**, inside the `pushing` branch after adding acceleration:
  ```
  var dir := move.normalized()
  var lateral := s.vel - dir * s.vel.dot(dir)
  s.vel -= lateral * minf(1.0, SimConfig.GRIP * dt)
  s.facing = dir
  ```

## Done when

1. `python tools/rr.py check P1-04` prints `PASS P1-04`.
2. Run `python tools/rr.py done P1-04`, then commit.
