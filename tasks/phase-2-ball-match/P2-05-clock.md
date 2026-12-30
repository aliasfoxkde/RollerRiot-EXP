# P2-05: Clock, overtime and match end

**Create or edit only:** `src/sim/match_sim.gd`

**Acceptance tests (locked, read them first):** `tests/test_match.gd`

## Extend `_goal`
If `state.overtime` or the new score >= TARGET_SCORE: phase FINISHED, append `{"type": "finished"}`, return. Otherwise the goal pause as before.

## `_clock(dt)`: the last line of `step` (PLAY only)
`clock = max(0, clock - dt)`. If clock > 0 return. If not overtime and the scores are equal: `overtime = true`, `clock = OVERTIME_SECONDS`, append `{"type": "overtime"}`, return. Otherwise FINISHED.

## Done when

1. `python tools/rr.py check P2-05` prints `PASS P2-05`.
2. Run `python tools/rr.py done P2-05`, then commit.
