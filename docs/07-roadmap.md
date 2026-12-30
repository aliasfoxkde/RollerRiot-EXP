# Roadmap

Phases run in order. Do not start a phase until the previous gate is met.

| Phase | Outcome | Exit gate | Tasks |
|---|---|---|---|
| 0 Setup | The toolchain works and the empty project boots. | P0 check passes on your machine. | 1 |
| 1 Movement | Skaters accelerate, carve, brake, boost, collide and stay in the arena. No graphics. | All movement, arena, collision and sim tests pass. | 7 |
| 2 Ball and match rules | Possession, passing, pushing, scoring, clock. Still no graphics. | A match can be won, using scripted commands only. | 5 |
| 3 AI | Ten AI skaters play a real game that produces goals. | `test_full_match` passes: six AI matches with at least 12 goals in total and at most one 0-0. | 4 |
| 4 Playable | A human can play a full match with placeholder shapes. This is the first real milestone. | The human plays a whole match with keyboard and with gamepad. | 9 |
| 5 Look and feel | Comic cel-shaded style using code only. | Human compares screenshots with docs/reference/ and accepts. | 9 |
| 6 Real art (optional, human-assisted) | Replace primitive figures with rigged models. A small local model cannot create these; a human sources them. | Models load, animate and read clearly at gameplay distance. | 5 |
| 7 Release | Settings, onboarding, export. | A friend installs it and plays without your help. | 6 |

## Deliberately not planned
Online play, accounts, progression, store, campaign, multiple arenas, tricks beyond the evade spin.
