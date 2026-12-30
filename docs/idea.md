# Roller Riot — scope for the AAK build

## What this is
Roller Riot is a 5v5 roller-derby arena game built in Godot 4.7.2 (GDScript), rendered
with the `gl_compatibility` renderer. Two teams of five skaters — Riot (pink `#FF2E91`)
vs Blitz (lime `#B7F52B`) — compete on a track; the human controls one skater. The
simulation is deterministic and headless-testable; the view layer draws it.

## Current state
- The simulation, AI and rules are complete: **61/61 tests pass**
  (`python3 tools/rr.py check P6-02`).
- Features exist and are wired end-to-end: replay system, track selection, powerups,
  HUD, chase camera, splash screen, menu, settings, minimap, debug overlay, arena
  visual pass, skater outline meshes.
- **BUT the presentation layer is broken.** A human played the game and reported it is
  "completely broken": the menu is unusable and the game does not look like the concept art.

## The bugs to fix (reported by a human player)
1. **Menu buttons jammed top-left** instead of centred on screen. The menu `VBoxContainer`
   uses `set_anchors_preset(Control.PRESET_CENTER)` yet renders at the top-left. The HUD
   works around the same problem with explicit viewport-relative positioning in
   `hud.gd _layout()` — anchors appear unreliable in this setup. Diagnose the real cause.
2. **Splash screen does not cover the menu** — the menu buttons show through the splash.
   Likely cause: the `Menu` VBox is added to the tree *after* the `Splash` ColorRect (so it
   draws on top) and is never set `visible = false` during the splash phase. Verify and fix
   the draw order / visibility.
3. **Light-blue background instead of the dark splash** — the `WorldEnvironment` sky from
   `world_view.gd` shows through (it is `visible = false` but its environment still applies).
   The splash must be an opaque dark (`#101116`) full-screen cover.
4. **Game render does not match the concept art** — verify the in-game view against
   `docs/reference/` and fix what diverges. (Some render work has landed since the report;
   the research stage should establish the *current* state before fixing.)

## Track/map requirements
- **One track must match the rendered artwork** in `docs/reference/` (concept-arena.jpg).
- **Additional tracks** must be created for various gameplay types: more derby-like arenas,
  different layouts, obstacles, and visual themes. The game should have multiple maps to
  choose from, not just one.
- Each track should have a distinct visual identity while honoring the comic-book
  roller-derby style.

## Quality bar — VISUAL FIDELITY IS THE PRIORITY
- **The game's visual graphics must be a one-to-one replica of the character art in
  `docs/reference/`, honoring the comic-book roller-derby style.** This is the top
  priority for this build.
- **Gameplay reference**: `docs/reference/game-play_reference.png` shows the target
  in-game look — HUD layout, arena style, character rendering, and overall composition.
  The game should match this reference closely.
- Visual targets: `docs/reference/` (concept-overview.jpg, concept-arena.jpg,
  concept-characters.jpg, comic_cell_shaded_character_sheet.jpg, game-play_reference.png).
  The skater models, arena, HUD, and overall look must match these references exactly —
  same proportions, same color treatment, same comic-cell shading style.
- Palette (`docs/05-art-and-audio.md`): riot pink `#FF2E91`, blitz lime `#B7F52B`,
  chalk `#F4F0E8`, ball `#36D9F2`.
- The game should read as a comic-book roller-derby match, not programmer-art placeholders.
- **Acceptance**: a human/vision model comparing screenshots to `docs/reference/` must
  confirm the game looks like the concept art, not just "close enough".

## Hard constraints
- Godot 4.7.2, GDScript. **Never** edit `tests/`, `tools/`, `tasks/`, or
  `src/sim/sim_config.gd` — they are locked and `tools/rr.py` detects changes. New tests
  for this build must live outside `tests/` (e.g. a new top-level folder).
- `python3`, not `python` (`python` is not on PATH).
- No `randf()` / `randi()` / `randomize()` / clock in `src/sim` or `src/ai` (determinism).
- All 61 existing tests must keep passing (`python3 tools/rr.py check P6-02`).
- `gdlint src/` must pass (config: `gdlintrc`).
- CC0 art only, recorded in `assets/LICENSES.md`.

## Definition of done
- **Visual fidelity (TOP PRIORITY)**: the game's graphics are a one-to-one replica of the
  character art in `docs/reference/`, honoring the comic-book roller-derby style. Skater
  models, arena, and overall look match the references exactly.
- The menu is centred and usable: every button clickable, correct labels, centred layout.
- The splash fully covers the screen with the dark background; the menu is hidden until the
  splash fades out.
- 61/61 tests pass; `gdlint src/` passes.
- Screenshots are captured (`xvfb-run -a godot --path . --resolution 1440x810
  res://tools/shot.tscn` writes `shots/shot_*.png`) and **visually checked against
  `docs/reference/` by a human/vision model** — a passing test suite does not prove the
  game looks right. The visual check must confirm the game looks like the concept art,
  not just "close enough".

## Notes for the build
- Express visual acceptance criteria as **testable node properties** (positions, sizes,
  visibility, draw order, anchor values) so they can be checked headless. The existing view
  tests (`tests/test_view_*.gd`, `tests/test_hud.gd`) show the pattern: instantiate
  `main.tscn`, await physics frames, assert on node state.
- The root cause of the menu/splash bugs is **not yet confirmed**. The research stage must
  reproduce and diagnose before the design stage commits to a fix. Do not assume the
  suspected causes above are correct.
- Fun, sound, feel and real gamepad support are out of scope for this pass and remain
  UNVERIFIED; do not invent results for them.