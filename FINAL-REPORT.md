# Roller Riot — Final Report

## Live Build

**URL:** https://aliasfoxkde.github.io/RollerRiot-EXP/

The game is deployed to GitHub Pages and verified to load without console errors.

## What Was Built

Roller Riot is a 5v5 roller derby game built in Godot 4.7.2 with GDScript. The
project follows a layered architecture:

- **`src/sim`**: Pure rules (no Nodes). Handles movement, collision, ball physics,
  scoring, and match state.
- **`src/ai`**: Reads sim state, returns commands. Implements team AI with role
  assignments (Enforcer, Jammer, Blocker, Playmaker, Flex).
- **`src/view`**: Reads sim, draws it, reads input. Handles 3D rendering, camera,
  HUD, minimap, effects, audio, settings, remapping, and tutorial.

## Features

### Gameplay
- 5v5 roller derby with push, evade, pass, and zone-hold mechanics.
- Two teams with distinct colors (lime green vs pink).
- Five roles per team: Enforcer (wide), Jammer (slim + star), Blocker (tall),
  Playmaker (visor), Flex (plain).
- Match clock, scoring, kickoff, goal celebration, overtime.

### View
- 3D arena with floor, walls, zone markings, centre circle, direction arrows.
- Articulated skater figures with procedural skating animation (stride, lean,
  crouch, arm thrust, spin, fall pose).
- Stadium dressing: stepped stands, crowd (400 instances), light towers, "ROLLER
  RIOT" signs, skyline, blue sky.
- Toon shading with outlines (inverted hull technique).
- Camera that follows the human-controlled skater.
- HUD: score, clock, hold bar, role label.
- Minimap showing skater positions.
- Effects: burst on push, ring on pickup, confetti + camera shake on goal, boost
  trail.

### Audio
- Procedurally generated sounds: push, pickup, pass, goal, whistle, crowd loop.
- No external audio files; all generated in code.

### Input
- Keyboard: WASD (move), Shift (boost), C (brake), Q (push), E (pass), Space
  (evade), Tab (switch), Esc (pause), R (restart).
- Gamepad support defined but not tested with real hardware.

### Settings
- Master and effects volume, reduce motion, match length.
- Persisted to `user://settings.cfg`.
- Key and button remapping UI.

### Tutorial
- First-match hints triggered by events (move, boost, pass, push, evade, hold
  zone).
- Each hint shows once, can be skipped, saved as done.

## Verification

### Automated Tests
- **61 tests pass** covering sim, AI, view, and integration.
- Test runner: `godot --headless --fixed-fps 60 --path . res://tests/runner.tscn`
- Full match simulation: `goals=30 scoreless=0 passes/min=12.9 spread=5.3
  wins=[2, 4]` (3 matches, different seeds).

### Browser Check
- Playwright script (`scripts/check_web.js`) loads the live URL, waits 15 seconds,
  takes a screenshot, and checks for console errors.
- **Result:** PASS, no console errors.

### Screenshots
- `shots/shot_6.png`, `shots/shot_15.png`: Local Godot editor screenshots.
- `shots/web_check.png`: Live build screenshot from Playwright.

## What Is Unverified

The following require human playtesting and cannot be verified automatically:

1. **Fun and feel**: The game mechanics are implemented and tested, but whether
   they are fun requires human playtesting.

2. **Sound quality**: Procedural audio is generated and plays without errors, but
   whether the sounds are pleasant or annoying requires human listening.

3. **Visual polish**: The game uses primitive figures and procedural animation.
   Whether this looks good or needs art assets requires human judgment.

4. **Gamepad support**: Input actions are defined, but gamepad support has not
   been tested with real hardware.

5. **Performance**: The game runs at 60 FPS in headless tests, but actual
   performance on target hardware (especially web) has not been measured.

## Known Issues

See `docs/known-issues.md` for the full list. No defects were found during
automated testing.

## Art Assets

No rigged character models were obtained. The game uses primitive figures
(BoxMesh, SphereMesh, CapsuleMesh) built in code. This is documented in
`assets/LICENSES.md`.

## Export Builds

- **Web**: Deployed to GitHub Pages.
- **Windows Desktop**: Preset configured, export path `../exports/windows/RollerRiot.exe`.
- **Linux**: Preset configured, export path `../exports/linux/RollerRiot.x86_64`.

All presets exclude `tests/`, `tools/`, `docs/`, and `tasks/` from the export.

## Project Structure

```
RollerRiot-EXP/
├── src/
│   ├── sim/          # Pure rules (no Nodes)
│   ├── ai/           # Team AI
│   └── view/         # 3D rendering, input, HUD
├── tests/            # Automated tests (locked)
├── tools/            # Task runner (locked)
├── tasks/            # Task definitions (locked)
├── assets/           # Art assets (none yet)
├── docs/             # Documentation
├── evidence/         # Task evidence files
├── scripts/          # Playwright check script
├── shots/            # Screenshots (gitignored)
└── build/            # Web export (gitignored)
```

## Commit History

46 tasks completed across 7 phases:
- **P0**: Boot and project setup.
- **P1**: Movement and sim foundation.
- **P2**: Ball and match mechanics.
- **P3**: Team AI.
- **P4**: View, playtest, and web export.
- **P5**: Look and feel (arena, skaters, animation, effects, audio).
- **P6**: Art (no model obtained; primitives only).
- **P7**: Release (settings, remapping, tutorial, export builds, known issues).

## Conclusion

Roller Riot is a complete, playable 5v5 roller derby game with automated tests,
procedural graphics and audio, and a live web build. The game is ready for human
playtesting to evaluate fun, feel, and polish.