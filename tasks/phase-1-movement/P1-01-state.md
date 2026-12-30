# P1-01: Skater state and player command

**Create or edit only:** `src/sim/skater_state.gd`, `src/sim/player_command.gd`

**Acceptance tests (locked, read them first):** `tests/test_state.gd`

## `class_name SkaterState extends RefCounted`
| field | type | start value |
|---|---|---|
| id, team, role | int | from `_init(p_id := 0)`: team = 0 if id < 5 else 1; role = id % 5 |
| pos, vel | Vector2 | zero |
| facing | Vector2 | (0,1) for team 0, (0,-1) for team 1 |
| boost | float | SimConfig.BOOST_MAX |
| boosting | bool | false |
| push_cd, evade_cd, evade_time, stun_time, guard_time | float | 0.0 |

## `class_name PlayerCommand extends RefCounted`
`move: Vector2 = Vector2.ZERO`, and bools `boost, brake, do_push, do_pass, do_evade`, all false.
(`pass` is a GDScript keyword, which is why the names start with `do_`.)

## Done when

1. `python tools/rr.py check P1-01` prints `PASS P1-01`.
2. Run `python tools/rr.py done P1-01`, then commit.
