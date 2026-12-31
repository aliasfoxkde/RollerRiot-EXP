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
  HUD, minimap, effects, audio, settings, remapping, tutorial, replay system,
  track selection, and splash screen.

## Features

### Gameplay
- 5v5 roller derby with push, evade, pass, and zone-hold mechanics.
- Two teams with distinct colors (riot pink `#FF2E91` vs blitz lime `#B7F52B`).
- Five roles per team: Enforcer (wide), Jammer (slim + star), Blocker (tall),
  Playmaker (visor), Flex (plain).
- Match clock, scoring, kickoff, goal celebration, overtime.
- **Replay system**: Records last 5 seconds of gameplay at 60fps. Auto-triggers
  on goals and wins. Manual trigger with V key. 0.5x playback speed. Camera
  follows the human skater during replay.

### View
- 3D arena with floor, walls, zone markings, centre circle, direction arrows.
- **Track selection**: 4 tracks (Classic Oval, Neon Circuit, Inferno Ring, Thunder
  Dome) with different colors, difficulty, and powerup density. Track selection
  rebuilds the arena with track-specific colors.
- **Rigged humanoid characters** (CC0 model from Quaternius Ultimate Animated
  Character Pack) with 17 animations including Idle, Run, Walk, Punch, Victory,
  Death, Roll.
- Animations mapped to game states: idle, skate (Run), push (Punch), stunned
  (Death), celebrate (Victory).
- Team colors applied via material tinting (40% blend with team color) and
  emission (0.5 multiplier).
- **Outline meshes** on primitive figure for cel-shaded look (inverted hull
  technique with CULL_FRONT).
- Stadium dressing: stepped stands, crowd (400 instances), light towers, "ROLLER
  RIOT" signs (large font, no_depth_test), skyline, blue sky.
- **Neon aesthetic**: Emissive materials with SHADING_MODE_UNSHADED for track
  borders, lane markings, wall stripes, corner rings, zone discs, hold ring.
- Camera that follows the human-controlled skater (closer and lower for better
  visibility).
- **HUD**: Score plate with team colors, clock, "FIRST TO 5" target label, hold
  bar, role label, boost bar, banner for game events.
- Minimap showing skater positions.
- **Powerup system**: Spawns speed/shield/magnet powerups with glowing visuals.
  Collected powerups provide boost or other effects.
- Effects: burst on push, ring on pickup, confetti + camera shake on goal, boost
  trail, speed lines when boosting.

### Audio
- Procedurally generated sounds: push, pickup, pass, goal, whistle, crowd loop.
- No external audio files; all generated in code.

### Input
- Keyboard: WASD (move), Shift (boost), C (brake), Q (push), E (pass), Space
  (evade), Tab (switch), Esc (pause), R (restart), V (replay).
- Gamepad support defined but not tested with real hardware.

### Settings
- Master and effects volume, reduce motion, match length.
- Persisted to `user://settings.cfg`.
- Key and button remapping UI.

### Tutorial
- First-match hints triggered by events (move, boost, pass, push, evade, hold
  zone).
- Each hint shows once, can be skipped, saved as done.

### Splash Screen
- Timed splash screen with fade-in/out sequence.
- Shows "ROLLER RIOT" title and "5v5 Roller Derby Arena" subtitle.
- Auto-starts after 1 second only under the screenshot tool.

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
- `shots/shot_6.png`, `shots/shot_15.png`: Local Godot editor screenshots showing
  rigged humanoid characters with team colors, neon arena, HUD, and skyline.
- `shots/web_check.png`: Live build screenshot from Playwright.

### Replay System Verification
- Direct trigger: Records 70 frames, plays back at 0.5x, ends cleanly.
- Auto-trigger on goal: Forces a real goal (ball carried in zone for 2.5s),
  triggers "win" replay with 300 frames, ends cleanly.
- Camera follows human skater during replay.

### Track Selection Verification
- Track selection rebuilds arena with track-specific colors.
- Verified: Classic Oval (dark floor, pink accent, lime lanes) → Inferno Ring
  (dark red floor, orange accent, gold lanes).
- No child duplication after rebuild (162 children before and after).

## What Is Unverified

The following require human playtesting and cannot be verified automatically:

1. **Fun and feel**: The game mechanics are implemented and tested, but whether
   they are fun requires human playtesting.

2. **Sound quality**: Procedural audio is generated and plays without errors, but
   whether the sounds are pleasant or annoying requires human listening.

3. **Visual polish**: The game uses a CC0 rigged humanoid model with team color
   tinting and outline meshes. Whether this matches the reference art in
   `docs/reference/` requires human judgment.

4. **Gamepad support**: Input actions are defined, but gamepad support has not
   been tested with real hardware.

5. **Performance**: The game runs at 60 FPS in headless tests, but actual
   performance on target hardware (especially web) has not been measured.

## Known Issues

See `docs/known-issues.md` for the full list. No defects were found during
automated testing.

## Art Assets

**Rigged character model obtained:**
- File: `assets/models/skater.glb`
- Source: https://cdn.cinevva.com/assets/packs/quaternius/ultimate-animated-characters/Casual_Female.glb
- Author: Quaternius
- Licence: CC0 1.0 (free for personal and commercial use, no attribution required)
- Date: 2026-12-30
- 17 animations including Idle, Run, Walk, Punch, Victory, Death, Roll

Recorded in `assets/LICENSES.md`.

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
│   └── view/         # 3D rendering, input, HUD, replay, tracks
├── tests/            # Automated tests (locked)
├── tools/            # Task runner (locked)
├── tasks/            # Task definitions (locked)
├── assets/
│   ├── models/
│   │   └── skater.glb  # CC0 rigged character
│   └── LICENSES.md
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
- **P6**: Art (CC0 rigged character model integrated).
- **P7**: Release (settings, remapping, tutorial, export builds, known issues).

Additional features added post-release:
- Replay system with auto-trigger on goals/wins and manual V key trigger.
- Track selection with 4 tracks and arena rebuild.
- Timed splash screen with fade-in/out.
- HUD rework to reference layout (score plate, clock, target label).
- Camera improvement (closer and lower).
- Outline meshes for cel-shaded look.
- Sign text visibility fix (larger font, no_depth_test).
- Powerup system with glowing visuals.
- Speed lines effect when boosting.

### AAK Harness Completion (2026-12-31)

Completed 13 tickets through the Autonomous-Agent-Kit gated harness:
- **T-001a/b**: Headless viewtests runner with pytest-compatible wrapper.
- **T-002–T-005**: Menu geometry fixes, button tests, splash opacity, timing constants.
- **T-006–T-009**: Palette module (`src/view/palette.gd`) migration across world, arena, HUD, minimap, track, and skater views.
- **T-010**: Visual evidence captured and compared against `docs/reference/` concept art.
- **T-011**: Lint and 61-test gate verification.
- **T-012**: Layering and determinism constraints verified.
- **T-013**: CC0 art license record verified.

**Bug fix**: Infinite loop tween in `src/view/powerup_system.gd:49` — changed `create_tween()` to `node.create_tween()` so tween is bound to the powerup node and automatically killed when freed. Removed dead `_powerup_glow()` function from `src/view/effects.gd`.

**Verification**: All gates pass (gdlint, 61/61 tests), web deployment successful, no console errors.

## Conclusion

Roller Riot is a complete, playable 5v5 roller derby game with automated tests,
rigged humanoid characters, procedural audio, replay system, track selection,
and a live web build. The game is ready for human playtesting to evaluate fun,
feel, and polish.