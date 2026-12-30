# Architecture

```
input ──> PlayerInput ──> command ─┐
                                   v
          TeamAI (reads sim) ──> MatchSim.step() ──> state + events ──> view, HUD, audio
```

| folder | may use | must not |
|---|---|---|
| `src/sim` | math, other sim classes, TeamAI from `MatchSim.step` | Nodes, Input, time, global random, files |
| `src/ai` | reading the sim | changing the sim |
| `src/view` | reading the sim, Input, Nodes | changing the sim (only `main.gd` calls `step`) |

## Why
The entire game runs without a window, so it can be tested in seconds and replays identically from a seed. Attempt 1 spread rules across Node callbacks in two different tick rates.

## Coordinates
Sim `Vector2(x, y)` = world `Vector3(x, 0, y)`. Camera looks toward +y, so **screen right is -x**.

## Order of one tick
kickoff or goal pause (return early) → AI commands, human overrides → movement → separation → walls → evade → push → pass → ball → pickup → zone hold → clock.

## Events
`play`, `pickup{id}`, `pass{id,target}`, `push{id,victim}`, `goal{team}`, `overtime`, `finished`. They are cleared at the start of each step, so the view reads them right after stepping.

## Final file map
```
src/sim/  sim_config skater_state player_command arena movement collision ball_state ball contact match_state scoring match_sim
src/ai/   team_ai
src/view/ main.tscn main player_input world_view chase_camera hud minimap (+ Phase 5-7 files)
```
