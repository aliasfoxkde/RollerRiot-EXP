# P4-07: HUD

**Create or edit only:** `src/view/main.gd`, `src/view/hud.gd`

**Acceptance tests (locked, read them first):** `tests/test_hud.gd`

## `hud.gd extends CanvasLayer`, `update(sim, human_id, paused)`
| node name | type | content |
|---|---|---|
| ScoreLabel | Label | `"%d - %d" % [score[0], score[1]]` |
| ClockLabel | Label | m:ss of `ceil(clock)`, for example 65.2 gives `1:06` |
| HoldBar | ProgressBar | `max_value = 1`, `step = 0`, value = `hold / HOLD_SECONDS`; visible when hold > 0 |
| PauseMenu | Panel | visible only while paused; text lists the controls |

Also (not tested): boost bar bottom centre, a centre banner for KICKOFF countdown, GOAL, OVERTIME and the final result with "R to restart". Layout: docs/05-art-and-audio.md.

## Done when

1. `python tools/rr.py check P4-07` prints `PASS P4-07`.
2. Run `python tools/rr.py done P4-07`, then commit.
