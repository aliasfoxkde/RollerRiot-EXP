# P1-03: Accelerate, coast and brake

**Create or edit only:** `src/sim/movement.gd`

**Acceptance tests (locked, read them first):** `tests/test_move_basic.gd`

## `class_name Movement`, `static func step(s: SkaterState, cmd: PlayerCommand, dt: float) -> void`

Write these steps in this order. Do not handle boost or stun yet.
1. `move = cmd.move.limit_length(1.0)`, `pushing = move.length() > 0.1`
2. `top = TOP_SPEED * ROLE_SPEED[s.role]`, `accel = ACCEL * ROLE_ACCEL[s.role]`
3. if `cmd.brake`: `s.vel = s.vel.move_toward(Vector2.ZERO, BRAKE * dt)`
   elif `pushing`: `s.vel += move * accel * dt`
   else: `s.vel = s.vel.move_toward(Vector2.ZERO, FRICTION * dt)`
4. if `s.vel.length() > top`: `s.vel = s.vel.move_toward(s.vel.normalized() * top, BRAKE * dt)`
5. `s.pos += s.vel * dt`

Never multiply `vel` or `pos` by a per-frame constant without `dt`.

## Done when

1. `python tools/rr.py check P1-03` prints `PASS P1-03`.
2. Run `python tools/rr.py done P1-03`, then commit.
