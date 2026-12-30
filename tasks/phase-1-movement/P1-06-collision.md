# P1-06: Skaters cannot overlap

**Create or edit only:** `src/sim/collision.gd`

**Acceptance tests (locked, read them first):** `tests/test_collision.gd`

## `class_name Collision`, `static func separate(skaters: Array) -> void`
For every pair `i < j` (a = skaters[i], b = skaters[j]):
1. `d = b.pos - a.pos`, `dist = d.length()`. Skip if `dist >= 2 * SKATER_RADIUS`.
2. `n = d / dist` if `dist > 0.0001` else `Vector2.RIGHT`
3. move a by `-n * overlap/2`, b by `+n * overlap/2`
4. `closing = (a.vel - b.vel).dot(n)`. If > 0: `a.vel -= n * closing * 0.5`, `b.vel += n * closing * 0.5`

## Done when

1. `python tools/rr.py check P1-06` prints `PASS P1-06`.
2. Run `python tools/rr.py done P1-06`, then commit.
