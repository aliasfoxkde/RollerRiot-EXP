# P1-02: Arena geometry

**Create or edit only:** `src/sim/arena.gd`

**Acceptance tests (locked, read them first):** `tests/test_arena.gd`

## `class_name Arena` (static functions only)
- `zone_center(team: int) -> Vector2`: (0, +ZONE_OFFSET) for team 0, (0, -ZONE_OFFSET) for team 1.
- `in_zone(pos: Vector2, team: int) -> bool`: distance to `zone_center(team)` <= ZONE_RADIUS.
- `clamp_point(p: Vector2, margin: float) -> Vector2`, rounded rectangle:
  1. `inner = Vector2(HALF_WIDTH - CORNER_RADIUS, HALF_LENGTH - CORNER_RADIUS)`
  2. `c = p.clamp(-inner, inner)`, `d = p - c`, `limit = CORNER_RADIUS - margin`
  3. if `d.length() > limit` return `c + d.normalized() * limit`, else return `p`
- `confine(s: SkaterState) -> void`: `fixed = clamp_point(s.pos, SKATER_RADIUS)`. If it differs from `s.pos`: `n = (s.pos - fixed).normalized()`; if `s.vel.dot(n) > 0` subtract `n * s.vel.dot(n)` from `s.vel`; set `s.pos = fixed`.

## Done when

1. `python tools/rr.py check P1-02` prints `PASS P1-02`.
2. Run `python tools/rr.py done P1-02`, then commit.
