# P4-06: Pause and restart

**Create or edit only:** `src/view/main.gd`

**Acceptance tests (locked, read them first):** `tests/test_view_flow.gd`

- `pause` (just pressed) toggles `paused`. While paused do not call `sim.step`.
- `restart`, only when the phase is FINISHED: `new_match()` does `seed_value += 1`, new `MatchSim`, `human_id = 0`, `paused = false`.
- Do not use `get_tree().paused`.

## Done when

1. `python tools/rr.py check P4-06` prints `PASS P4-06`.
2. Run `python tools/rr.py done P4-06`, then commit.
