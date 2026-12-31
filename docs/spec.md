# Spec — Roller Riot presentation fix

Derived from `docs/intake.md` (authoritative scope) and `docs/research.md`
(diagnosed root causes). Out-of-scope items from the intake (fun, sound, feel,
gamepad, online play, accounts, progression, store, campaign, multiple arenas,
momentum/fatigue/streak systems, sim/AI/tuning changes) are deliberately not
listed here.

## Requirements

- R-001: The menu is centred on screen.
  Accept: Given the game is launched at 1440x810 and the splash has faded out,
  the menu container's centre is at the viewport centre (720, 405) within ±2 px,
  and its top-left corner is not at (0, 0).

- R-002: Every menu button is clickable.
  Accept: Given the menu is visible, each button (START MATCH, SELECT TRACK,
  SETTINGS, QUIT) has a rect fully inside the viewport, and a synthetic click at
  each button's global centre activates that button.

- R-003: Menu buttons show correct labels.
  Accept: Given the menu is visible, the four buttons display exactly
  "START MATCH", "SELECT TRACK", "SETTINGS" and "QUIT" respectively — no empty,
  truncated or garbled text.

- R-004: The splash screen fully covers the screen with an opaque dark background.
  Accept: Given the game is launched, at any moment during the splash phase the
  captured 1440x810 frame shows colour #101116 at all four corners and at the
  frame centre, with no sky-blue #5FB4F0 pixels visible anywhere.

- R-005: The menu is hidden while the splash is showing.
  Accept: Given the splash phase is active, no menu button pixels are drawn over
  the splash; a frame captured during the splash shows only the splash content
  (title "ROLLER RIOT", subtitle "5v5 Roller Derby Arena") on the dark
  background.

- R-006: The menu appears after the splash fades out.
  Accept: Given the splash has been showing for more than 2 seconds and its
  fade-out has completed, the menu becomes visible and interactive and the
  splash is no longer drawn.

- R-007: The in-game render matches the concept-art direction.
  Accept: Given a match is in progress, a screenshot captured via
  `xvfb-run -a godot --path . --resolution 1440x810 res://tools/shot.tscn`
  shows the arena, skaters and team colours per `docs/reference/`, and a
  human/vision model confirms the match against the reference images.

- R-008: The palette is exactly the fixed one.
  Accept: Given rendered frames, riot pink is #FF2E91, blitz lime is #B7F52B,
  chalk is #F4F0E8, ball is #36D9F2 and splash dark is #101116, per
  `docs/05-art-and-audio.md`, which is authoritative over anything currently
  rendered.

- R-009: Root causes are fixed, not papered over.
  Accept: Given the three reported symptoms (menu jammed top-left, splash not
  covering the menu, light-blue sky showing through), each traces to the root
  cause recorded in `docs/research.md`, and the change addresses that cause
  rather than adding a new viewport-relative workaround layer on top of the
  existing HUD layout pattern.

- R-010: Visual acceptance criteria are checked headless as node properties.
  Accept: Given a headless Godot run, a test suite located outside `tests/`
  asserts node properties (positions, sizes, visibility, draw order, anchor
  values) for the menu and splash, and every assertion passes.

- R-011: Screenshots are captured and visually checked against the reference.
  Accept: Given the command
  `xvfb-run -a godot --path . --resolution 1440x810 res://tools/shot.tscn`,
  screenshots are produced for the splash phase and for in-game play, and a
  human/vision model compares them against `docs/reference/`. A passing test
  suite alone is not accepted as visual proof.

- R-012: All 61 existing tests keep passing.
  Accept: Given `python3 tools/rr.py check P6-02`, the output prints
  `RESULT passed=61 failed=0` and `PASS`.

- R-013: Lint passes.
  Accept: Given `gdlint src/`, the exit code is 0 and no warning is emitted.

- R-014: Locked files are untouched.
  Accept: Given `git status --porcelain`, no change appears under `tests/`,
  `tools/`, `tasks/`, or `src/sim/sim_config.gd`.

- R-015: Sim and AI stay deterministic.
  Accept: Given `rg -n "randf|randi|randomize|Time\.get_ticks" src/sim src/ai`,
  there are no matches.

- R-016: Layering is preserved.
  Accept: Given `rg -n "extends Node" src/sim`, there are no matches; `src/ai`
  only reads sim state and returns commands; `src/view` only reads sim, draws,
  and reads input.

- R-017: New art is CC0 only and recorded.
  Accept: Given `assets/LICENSES.md`, every asset under `assets/` is listed with
  a CC0 licence; no paid asset and no new dependency beyond what the repo
  already pins is introduced. If this pass adds no new asset, the file is
  unchanged and the requirement still holds.
