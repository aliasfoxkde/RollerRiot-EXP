# P4-02: Run the sim from the main scene

**Create or edit only:** `src/view/main.gd`

**Acceptance tests (locked, read them first):** `tests/test_input_sim.gd`

## `main.gd`
- `var sim: MatchSim`, `var human_id := 0`, `var paused := false`, `var seed_value := 1`
- `_ready`: `sim = MatchSim.new(seed_value)`
- `_physics_process`: `sim.step({human_id: PlayerInput.build_command()})`

The sim is stepped ONLY here. No gameplay code in `_process`, and no other node may change the sim.

## Done when

1. `python tools/rr.py check P4-02` prints `PASS P4-02`.
2. Run `python tools/rr.py done P4-02`, then commit.
