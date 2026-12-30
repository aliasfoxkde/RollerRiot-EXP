# P3-04: Full AI match gate

**Create or edit only:** `src/ai/team_ai.gd`

**Acceptance tests (locked, read them first):** `tests/test_full_match.gd`

## Goal
Six complete AI-vs-AI matches behave like games: goals are scored, no clumping, no pass spam, deterministic.

## If it fails
Do NOT change `sim_config.gd` or the test. The design was proven to pass this gate, so a failure means code differs from an earlier task. Read the printed line `goals= scoreless= passes/min= spread=` and then:
| symptom | look at |
|---|---|
| goals near 0 | guard rule (P2-03 step 4), in-zone carrier logic (P3-02), only the chaser pushes (P3-03) |
| pass spam | `carry_time` reset in `Ball.give`, the pass conditions in P3-02 |
| clumping | slot lists in P3-01 and P3-03 |
| same seed differs | random calls or iteration over an unordered source |

## Done when

1. `python tools/rr.py check P3-04` prints `PASS P3-04`.
2. Run `python tools/rr.py done P3-04`, then commit.
