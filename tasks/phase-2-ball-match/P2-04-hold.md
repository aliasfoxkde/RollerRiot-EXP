# P2-04: Zone hold and goal

**Create or edit only:** `src/sim/scoring.gd`, `src/sim/match_sim.gd`

**Acceptance tests (locked, read them first):** `tests/test_scoring.gd`

## `class_name Scoring`, `static update_hold(state, ball, skaters, dt) -> int`
- If the ball is not CARRIED, or the carrier is stunned or not in their attacking zone: `hold = 0`, `hold_id = -1`, return -1.
- If `hold_id != carrier.id`: `hold = 0`, `hold_id = carrier.id`.
- `hold += dt`. If `hold < HOLD_SECONDS - 0.0001` return -1. Else reset both and return the carrier's team.

## In `MatchSim`
After pickup: call it. If it returns a team, `_goal(team)` and return.
`_goal(team)`: `score[team] += 1`, append `{"type": "goal", "team": team}`, phase GOAL, `phase_time = GOAL_PAUSE_SECONDS`.

## Done when

1. `python tools/rr.py check P2-04` prints `PASS P2-04`.
2. Run `python tools/rr.py done P2-04`, then commit.
