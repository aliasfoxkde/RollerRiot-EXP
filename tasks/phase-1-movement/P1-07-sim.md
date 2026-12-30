# P1-07: Match simulation skeleton

**Create or edit only:** `src/sim/ball_state.gd`, `src/sim/match_state.gd`, `src/sim/match_sim.gd`, `src/ai/team_ai.gd`

**Acceptance tests (locked, read them first):** `tests/test_sim.gd`

## `class_name BallState extends RefCounted`
`enum Mode { FREE, CARRIED, FLIGHT }`, `mode: Mode = Mode.FREE`, `pos`, `vel` (Vector2), `carrier = -1`,
`passer = -1`, `target = -1`, `flight_time = 0.0`, `carry_time = 0.0`, `locked_id = -1`, `locked_time = 0.0`

## `class_name MatchState extends RefCounted`
`enum Phase { KICKOFF, PLAY, GOAL, FINISHED }`, `phase: Phase = Phase.KICKOFF`, `phase_time = KICKOFF_SECONDS`,
`clock = MATCH_SECONDS`, `overtime = false`, `score: Array[int] = [0, 0]`, `hold = 0.0`, `hold_id = -1`

## `class_name MatchSim extends RefCounted`: the whole game, no Nodes
Fields: `skaters: Array` (10 SkaterState, index == id), `ball: BallState`, `state: MatchState`,
`rng: RandomNumberGenerator`, `ai_enabled := true`, `events: Array`, `tick := 0`.

- `_init(seed_value := 1)`: set `rng.seed`, create the skaters, call `reset_positions()`.
- `static spawn_position(id) -> Vector2`: x = `(id % 5 - 2) * 4.0`; y = side * row, side = -1 for id < 5 else +1, row = 6 if `id % 5 == 0` else 10.
- `reset_positions()`: each skater gets spawn_position plus `Vector2(rng.randf_range(-0.4,0.4), rng.randf_range(-0.4,0.4))`; reset vel, facing, boost, boosting and ALL timers to their start values; `ball = BallState.new()`; `state.hold = 0`, `state.hold_id = -1`.
- `step(commands: Dictionary = {})` in this order:
  1. `events.clear()`, `tick += 1`, `dt = SimConfig.DT`
  2. FINISHED: return
  3. KICKOFF: `phase_time -= dt`; when <= 0 set PLAY and append `{"type": "play"}`; return
  4. GOAL: `phase_time -= dt`; when <= 0: `reset_positions()`, phase KICKOFF, `phase_time = KICKOFF_SECONDS`; return
  5. `var cmds := TeamAI.commands(self) if ai_enabled else {}` then `cmds.merge(commands, true)`.
     **Human commands must override AI commands. Attempt #1 got this backwards.**
  6. for every skater: missing command = `PlayerCommand.new()`; `Movement.step`
  7. `Collision.separate(skaters)`, then `Arena.confine` on every skater

## `src/ai/team_ai.gd`: stub for now
`class_name TeamAI` with `static func commands(_sim: MatchSim) -> Dictionary: return {}`

## Done when

1. `python tools/rr.py check P1-07` prints `PASS P1-07`.
2. Run `python tools/rr.py done P1-07`, then commit.
