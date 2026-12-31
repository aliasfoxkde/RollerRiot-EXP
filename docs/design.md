# Design — Roller Riot presentation fix

Design for every requirement in `docs/spec.md` (R-001 … R-017). Inputs:
`docs/intake.md` (authoritative scope), `docs/research.md` (diagnosed root
causes, probe-verified), `docs/05-art-and-audio.md` (palette authority),
`docs/03-architecture.md` (layering), `docs/04-gdscript-pitfalls.md`.

This pass is presentation-only. `src/sim` and `src/ai` are not touched; the
61-test contract defines the behaviour that must not change. Every design
decision below names the requirement it serves and the alternative that lost.

## Root causes (R-009)

Each reported symptom traces to a root cause recorded in `docs/research.md`.
The design fixes the cause; it adds no new viewport-relative workaround layer
on top of the existing HUD `_layout()` pattern, which is left in place
(intake assumption 6).

| Symptom | Root cause (probe-verified) | Fix in this design |
|---|---|---|
| Menu jammed top-left (R-001) | `menu.gd _ready()` calls `set_anchors_preset(Control.PRESET_FULL_RECT)` **after** `add_child()`; offsets collapse to `(0,0,-1440,-810)`, the Menu Control resolves to `size=(0,0)`, and the inner `MenuBox` inherits the broken rect so its `PRESET_CENTER` anchors resolve to `(0,0)`. `docs/evidence/anchor_test.gd` confirms `set_anchors_and_offsets_preset()` after `add_child` yields correct geometry. | D1: replace the anchor calls in `menu.gd` with `set_anchors_and_offsets_preset()` and centre `MenuBox` with explicit offsets. |
| Splash does not cover the menu (R-005) | Draw order: the `MenuBox` VBox is added after `Splash`, so it draws on top, and it is never set `visible=false` during the splash phase. | D3: `MenuBox.visible=false` at build time; `_show_menu()` sets it `true` after the fade-out completes. |
| Light-blue sky shows through (R-004) | The splash `ColorRect` has zero size (same anchor bug as above), so the `WorldEnvironment` background `#5FB4F0` is not covered. Fixing the geometry makes the splash cover the full screen. | D1 (geometry) + D2 (opaque from the first drawn frame). |

The `WorldEnvironment` in `world_view.gd` is left as-is: during the splash
phase the opaque full-screen `ColorRect` covers it; during the menu phase the
sky may apply behind the menu, which the intake accepts (research, Bug 3).

## Modules

Folder tree of the modules this pass touches or depends on. Dependencies point
toward the pure core; `src/sim` imports nothing from `src/view`.

```
src/
  sim/            rules, no Nodes. NOT TOUCHED this pass (R-012, R-015, R-016).
  ai/             reads sim, returns commands. NOT TOUCHED this pass.
  view/           reads sim, draws it, reads input.
    main.gd       orchestrator: owns the sim, spawns view nodes, steps the sim.
    menu.gd       splash + menu Control. THE module this pass fixes (R-001…R-006).
    palette.gd    NEW leaf module: the fixed palette as named constants (R-008).
    world_view.gd 3D world: environment, arena, skater nodes, ball (R-007, R-008).
    hud.gd        2D HUD overlay; _layout() left untouched (R-009).
    arena_view.gd arena geometry and dressing (R-007, R-008).
    skater_view.gd skater figures (R-007, R-008).
    minimap.gd    minimap drawing (R-008 literal migration only).
    track_system.gd track variant colours (R-008 literal migration where fixed).
viewtests/        NEW top-level folder: headless node-property tests (R-010).
  runner.gd       mirrors tests/runner.gd, loads res://viewtests/*.gd.
  runner.tscn     minimal scene attaching runner.gd.
  test_menu.gd    geometry, visibility, draw order, labels, click assertions.
docs/
  design.md       this document.
```

Import rules (unchanged from `docs/03-architecture.md`):

| module | may import | must not import |
|---|---|---|
| `src/sim` | math, other sim classes | Nodes, Input, time, global random, files |
| `src/ai` | reading the sim | changing the sim |
| `src/view` | reading the sim, Input, Nodes, `palette.gd` | changing the sim (only `main.gd` calls `step`) |
| `viewtests/` | `src/view` nodes, `res://tests/test_case.gd` (read-only) | editing anything under `tests/` |

`palette.gd` is a leaf: it imports nothing and is imported by view modules
only. It holds no Nodes and no state, so it cannot violate layering.

## Interfaces

Small surface, much behind it. Only the modules this pass touches are listed.

### `menu.gd` (Control) — the seam tests cross

Public surface (unchanged shape, fixed geometry):

- signals: `start_game`, `quit_game`.
- vars: `splash_timer: float` (seconds since build), `in_menu: bool`,
  `splash_fading: bool`, `selected_track: TrackSystem.TrackDesign`.
- child node names: `Splash` (ColorRect), `MenuBox` (VBoxContainer, renamed
  from `Menu` — see D3), `Title` (Label), `Subtitle` (Label).
- internal: `_show_menu()`, `_fade_out_splash()`, `_build_splash()`,
  `_build_menu()`.

The interface tests rely on is the node tree plus these vars: a test
instantiates `main.tscn`, awaits physics frames, then reads
`Menu/Splash`, `Menu/MenuBox`, `Menu/MenuBox/<Button>` geometry, visibility
and `text`, and drives `splash_timer` to cross phase boundaries. No new
public method is added; the existing vars are the seam.

### `palette.gd` (new leaf)

```gdscript
class_name Palette
const RIOT_PINK   := Color("#FF2E91")
const BLITZ_LIME  := Color("#B7F52B")
const CHALK       := Color("#F4F0E8")
const BALL        := Color("#36D9F2")
const SPLASH_DARK := Color("#101116")   # ink; also the splash background
const SKY         := Color("#5FB4F0")
const FLOOR       := Color("#34343C")
```

One constant per fixed-palette entry from `docs/05-art-and-audio.md`. View
modules reference `Palette.*` instead of hex literals. The interface is the
constant set; there is no behaviour behind it, and that is correct — it is a
single source of truth, not a module to deepen.

### `main.gd` (orchestrator)

Unchanged interface: `sim`, `human_id`, `paused`, `game_started`, `menu`,
`world_view`, `hud`, `_on_start_game()`. The menu fix does not alter how
`main.gd` spawns or steps anything (R-012: `test_view_flow`, `test_input_sim`
boot `main.tscn` and step the sim while the menu is showing).

### `viewtests/runner.gd`

Mirrors `tests/runner.gd` (which is locked and hardcodes `res://tests/`):
reads test file names from `OS.get_cmdline_user_args()`, loads
`res://viewtests/<name>.gd`, runs every `test_*` method, prints
`RESULT passed=<n> failed=<n>`, quits non-zero on failure or zero tests.

## Data

- **Splash/menu phase state** lives in `menu.gd` node properties:
  `splash_timer` (float seconds), `in_menu`, `splash_fading`,
  `MenuBox.visible`, `Splash.visible`, `Splash.modulate.a`. In-memory only;
  this pass adds no persistence. Settings persistence (`settings.gd`) exists
  and is out of scope.
- **Palette** is compile-time constants in `palette.gd`; no runtime state.
- **Timing constants** become named consts in `menu.gd` (single source of
  truth, D4): `SPLASH_SECONDS := 2.0`, `FADE_SECONDS := 0.4`, and the
  shot-tool auto-start threshold `1.0`. Values are unchanged from the current
  literals; the pass only names them.
- **Screenshots** are written by the locked `tools/shot.tscn` at fixed times
  (`1.0`, `6.0`, `15.0` s) to `shots/shot_<t>.png`. That tool is a process
  boundary; this pass does not add capture code.

## Errors

What can fail and who handles it:

- **Godot runtime errors do not stop the program** (`docs/04-gdscript-pitfalls.md`):
  a failing call returns early and the bug becomes a silent visual defect.
  Handling: `viewtests` assert node state (size, offsets, anchors, visibility)
  rather than trusting that a call succeeded; the runner fails any test that
  makes no assertions.
- **Zero-size controls from anchor misconfiguration** fail silently — the
  current Bug 1 is exactly this. Handling: D1 uses the probe-verified
  `set_anchors_and_offsets_preset()`; the test suite asserts
  `size == viewport` and offset values explicitly, so a regression fails a
  test instead of shipping a blank menu.
- **Missing nodes**: `menu.gd` already guards `_show_menu()` /
  `_fade_out_splash()` with `get_node_or_null`. The guards stay; the rename
  in D3 updates the one `get_node_or_null("Menu")` reference to `"MenuBox"`.
- **Tween on a freed node**: the splash fade tween targets a child of the
  menu. The menu is hidden, not freed, during a match, so the tween outlives
  its target; the null guard in `_fade_out_splash()` covers the rest.
- **Headless mouse simulation**: R-002 requires a synthetic click at each
  button's global centre. Primary mechanism: `Input.parse_input_event()` with
  `InputEventMouseButton` at the button's global centre, then assert the
  button's action fired. Conservative fallback, recorded here so the
  implementer does not improvise: if headless mouse events prove unreliable,
  the test asserts rect containment plus that each button's `pressed` signal
  is wired to its handler, and the limitation is noted in the evidence file.

## Determinism

- `src/sim` and `src/ai` are untouched: no `randf()` / `randi()` /
  `randomize()` / clock (R-015), no Nodes (R-016). The sim stays seeded
  (`MatchSim.new(seed_value)`) and headless-replayable.
- The view layer may use the engine clock (`Tween`, `_process` delta) for the
  splash fade — presentation only. This does not touch sim determinism.
- `viewtests` run under `--fixed-fps 60`. State-transition tests drive
  `splash_timer` directly (it is a public var) instead of waiting on
  wall-clock time, so phase assertions are deterministic. One end-to-end test
  awaits physics frames for the full splash→menu sequence; under fixed fps
  that is reproducible.
- No randomness, no network, no file reads in new code. The only file writes
  are the locked shot tool's screenshots (process boundary) and the test
  runner's stdout.

## Reuse

- `res://tests/test_case.gd` (`check`, `check_eq`, `check_near`) is reused
  read-only by `viewtests/test_menu.gd` via `extends`. Extending a locked file
  is not editing it.
- `tests/runner.gd` is the pattern for `viewtests/runner.gd`; it cannot be
  reused directly because it is locked and hardcodes `res://tests/`.
- `tools/shot.tscn` is reused as-is for R-011 screenshots (locked).
- Godot built-ins replace any custom code: `set_anchors_and_offsets_preset()`,
  `Tween`, `ColorRect`, `Input.parse_input_event()`. No new dependency is
  introduced (R-017: no new asset, no new pinned dependency).
- `docs/evidence/anchor_test.gd` is the probe that verified the anchor fix
  before this design committed to it; the implementer re-runs it if the
  engine version changes.

## Testing

Seams tests use; test public behaviour, fake only at process boundaries.

- **The seam is the node tree.** Tests cross the same seam the game does:
  instantiate `main.tscn`, await physics frames, read node properties. No
  fake is needed inside the view — the view *is* the boundary. The only
  process boundary is pixels: `xvfb-run` + the locked shot tool (R-011).
- **`viewtests/test_menu.gd`** asserts, per requirement:
  - R-001: `MenuBox` global rect centre within ±2 px of `(720, 405)`;
    top-left corner not `(0, 0)`.
  - R-002: each button rect fully inside the viewport; synthetic click at
    each button's global centre activates it (see Errors for the fallback).
  - R-003: button `text` is exactly `"START MATCH"`, `"SELECT TRACK"`,
    `"SETTINGS"`, `"QUIT"`.
  - R-004: `Splash` size equals the viewport, `color == #101116`,
    `modulate.a == 1.0` at the first drawn frame and throughout the splash
    phase; the frame centre pixel region is background (Title rect keeps
    `(720, 405)` clear — D2).
  - R-005: `MenuBox.visible == false` while the splash phase is active;
    child order is `[Splash, MenuBox]` (draw order alone is not the fix —
    visibility is; both are asserted).
  - R-006: after `splash_timer` crosses `SPLASH_SECONDS + FADE_SECONDS`,
    `MenuBox.visible == true` and `Splash.visible == false`.
  - Anchor/offset values: Menu Control anchors `(0,0,1,1)`, offsets
    `(0,0,0,0)`, `size == viewport` (the Bug 1 regression guard).
- **Run**: `godot --headless --fixed-fps 60 res://viewtests/runner.tscn --
  test_menu` prints `RESULT passed=<n> failed=0`. This is additional evidence
  for R-010; the locked gate `python3 tools/rr.py check P6-02` (R-012) is
  unaffected because `viewtests/` is outside `tests/`.
- **Existing 61 tests** are unchanged and must keep passing. The menu fix is
  visual only: it changes geometry and visibility, not sim stepping or the
  `main.gd` flow that `test_view_flow` / `test_input_sim` depend on.

## Requirements coverage

| Req | Where it is served |
|---|---|
| R-001 menu centred | D1 (anchor fix + MenuBox offsets); viewtests R-001 assertions |
| R-002 buttons clickable | D1 (geometry puts rects in-viewport); viewtests R-002 assertions |
| R-003 correct labels | labels already exact in `menu.gd`; viewtests R-003 assertions pin them |
| R-004 splash opaque dark | D1 (geometry) + D2 (opaque from frame 1, centre kept clear) |
| R-005 menu hidden during splash | D3 (`MenuBox.visible=false` until `_show_menu()`) |
| R-006 menu after fade-out | D3 + D4 (named timing consts; `_show_menu()` on fade completion) |
| R-007 render matches concept art | D6 (shot capture + vision comparison; conditional toon refinement) |
| R-008 exact palette | D5 (`palette.gd` single source of truth; literal migration) |
| R-009 root causes fixed | Root causes table; no new workaround layer; `hud.gd _layout()` untouched |
| R-010 headless node-property tests | Testing section; `viewtests/` folder and runner |
| R-011 screenshots checked | D6; locked `tools/shot.tscn`, vision model vs `docs/reference/` |
| R-012 61 tests pass | sim/ai untouched; menu fix is visual only; gate re-run |
| R-013 lint passes | changes stay in `src/view` + `viewtests/`; `gdlint src/` re-run |
| R-014 locked files untouched | only `src/view/*`, `viewtests/*`, `docs/design.md` change |
| R-015 sim/AI deterministic | no `src/sim`/`src/ai` edits; view clock use is presentation-only |
| R-016 layering preserved | import rules table; `palette.gd` is a leaf; no Nodes in sim |
| R-017 CC0 art only | no new asset; `assets/LICENSES.md` unchanged |

## Design decisions and the alternatives that lost

Recorded inline because `docs/adr/` is outside this step's file scope; each
entry sketches the second design and why it lost.

**D1 — Anchor fix at the single point in `menu.gd`.**
Winner: replace `set_anchors_preset()` with `set_anchors_and_offsets_preset()`
for the Menu Control, `Splash` and `Title`; centre `MenuBox` with
`PRESET_CENTER` plus offsets `(-200, -200, 200, 200)` so the 400×400 box sits
centred at `(720, 405)`. Probe-verified (`docs/evidence/anchor_test.gd`).
Loser 1: viewport-relative repositioning in `_process` like `hud.gd _layout()`
— violates R-009 (a new workaround layer), breaks on resize, and spreads the
fix across frames. Loser 2: restructure `main.gd` to set anchors before
`add_child()` — spreads the fix across two files and makes it depend on
creation order; the probe shows `set_anchors_and_offsets_preset()` is correct
after `add_child`, so the single-point fix suffices.

**D2 — Splash opaque from the first drawn frame; centre kept clear.**
Winner: the `Splash` ColorRect starts at `modulate.a == 1.0` (no background
fade); the fade-in applies only to `Title`/`Subtitle` text. The Title label
gets a rect in the upper region (e.g. `(0, 240, 1440, 160)`) so the exact
frame centre `(720, 405)` is background, satisfying R-004's centre-pixel
assertion; the subtitle stays at `(0, 450, 1440, 60)`.
Loser 1: keep the 0.5 s background alpha fade — during the fade the sky shows
through, violating R-004 "at any moment during the splash phase".
Loser 2: disable `WorldEnvironment` during the splash phase — a second
mechanism for one rule; the research shows the geometry fix alone hides the
sky, and the environment must stay for the in-game phase.

**D3 — Visibility is the draw-order fix; rename the inner container.**
Winner: `MenuBox.visible=false` at build time; `_show_menu()` sets it `true`
after the fade-out completes. Rename the inner VBoxContainer from `Menu` to
`MenuBox` to remove the name collision with the root Control (no external
reference exists — verified by search; the one internal
`get_node_or_null("Menu")` is updated).
Loser 1: `z_index` / `move_to_front()` — the menu is not part of the splash
phase; visibility is the semantic state, and z-index adds a parallel
mechanism that can drift. Loser 2: reorder children so Splash draws last —
fragments the build order and still needs the visibility toggle.

**D4 — Name the timing constants.**
Winner: `SPLASH_SECONDS := 2.0`, `FADE_SECONDS := 0.4`, shot-tool threshold
`1.0` as consts in `menu.gd`. Values unchanged; the pass only names them so
R-006's "more than 2 seconds" has one source. Loser: leave literals inline —
the standard requires one source of truth for each constant, and the test
suite references the same values.

**D5 — Palette as a leaf module.**
Winner: `src/view/palette.gd` with one constant per fixed-palette entry;
view modules reference `Palette.*`. Rendered colours do not change (research:
the current render already matches the palette); the module gives R-008 a
single place to check and stops drift across the 57 hex literals currently
spread over nine files. Migration scope: fixed-palette literals only
(pink/lime/chalk/ball/dark/sky/floor); non-palette track accents (e.g.
inferno `#FF6B35`) stay as-is — changing track art is not a requirement.
Loser: fix hex literals in place — no single source, drift already present
(e.g. arena walls `#0A0A12` vs ink `#101116`), and R-008 has nothing to point
at.

**D6 — In-game render: verify first, refine conditionally.**
Winner: capture via the locked shot tool (`shot_1.png` = splash phase,
`shot_6/15.png` = in-game), compare against `docs/reference/` with a
human/vision model (R-011), and fix divergences within the view layer.
Candidate refinement from research: apply `toon.gdshader` cel bands to skater
figures and arena floor if the vision model flags the flat look. The
`next_pass` outline path is **not** enabled under `gl_compatibility` unless a
fresh shot proves it renders (research flags it as unreliable there).
Loser: blind shader changes without a shot — R-007 acceptance is a visual
comparison, and a passing test suite alone is not accepted as visual proof.

**D7 — New tests in `viewtests/`, own runner.**
Winner: new top-level `viewtests/` folder with a runner mirroring
`tests/runner.gd`, extending `tests/test_case.gd` read-only.
Loser 1: add tests under `tests/` — locked (R-014). Loser 2: extend
`tests/runner.gd` to also load `viewtests/` — locked, and it would couple the
61-test gate to new code.

## Conservative, reversible choices (recorded per AAK rule 3)

- `hud.gd _layout()` is left in place (intake assumption 6); removing it is a
  larger, riskier change not required by any requirement.
- Splash timing values are unchanged, only named; reverting D4 is a one-line
  revert per constant.
- `WorldEnvironment` is untouched; the sky-behind-menu behaviour in the menu
  phase is accepted by the intake.
- The `Menu` → `MenuBox` rename is internal and reversible; no test or other
  module references the old name.
- No new asset, no new dependency, no locked-file edit (R-014, R-017).
