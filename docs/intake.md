# Intake — Roller Riot presentation fix

Source: `docs/idea.md` (scope for this AAK build), cross-checked against
`docs/01-product.md` and `docs/known-issues.md`. No human is available for this
interview; every gap was closed with a conservative, reversible choice and is
recorded under `## Assumptions`.

## Goal

Repair the presentation layer of Roller Riot so the game is playable and looks
like its concept art. A human player reported the build "completely broken":
menu buttons jammed top-left, the splash screen does not cover the menu, a
light-blue environment shows through the splash, and the in-game render
diverges from `docs/reference/`. The simulation, AI and rules are intact
(61/61 tests); this pass changes presentation only.

## Users

- One human player, offline, controlling one skater on team Riot (pink) against
  four AI teammates and five AI opponents (Blitz, lime).
- The AAK driver and its gates (lint, tests, screenshot capture) act as the
  automated reviewer of this pass.

## Must have

1. Menu centred and usable: every button clickable, correct labels, centred
   layout — not jammed top-left.
2. Splash screen fully covers the screen with an opaque dark (`#101116`)
   background; the menu is hidden until the splash fades out.
3. In-game render matches the concept-art direction (arena, skaters, palette)
   per `docs/reference/`.
4. Root causes diagnosed and fixed, not papered over with new workarounds;
   the suspected causes in `docs/idea.md` are hypotheses to verify, not facts.
5. Visual acceptance criteria expressed as testable node properties
   (positions, sizes, visibility, draw order, anchor values) checked headless.
6. Screenshots captured via `xvfb-run -a godot --path . --resolution 1440x810
   res://tools/shot.tscn` and visually checked against `docs/reference/`.

## Out of scope

- Fun, sound, feel, and real gamepad support: remain UNVERIFIED per
  `docs/known-issues.md`; do not invent results for them.
- Online play, accounts, progression, store, campaign, multiple arenas,
  momentum/fatigue/streak systems (per `docs/01-product.md`).
- Changes to simulation rules, AI behaviour, or match tuning.
- New art beyond what CC0 licensing allows and records in `assets/LICENSES.md`.

## Stack and platforms

- Godot 4.7.2, GDScript, `gl_compatibility` renderer.
- Headless test/screenshot environment: `python3` (not `python`), `xvfb-run`,
  `tools/rr.py` check harness.
- Web build target (GitHub Pages, per `docs/known-issues.md`); the
  `gl_compatibility` choice stays as-is.

## Constraints

- Never edit `tests/`, `tools/`, `tasks/`, or `src/sim/sim_config.gd` — locked,
  and `tools/rr.py` detects changes. New tests for this build live outside
  `tests/` (e.g. a new top-level folder).
- All 61 existing tests must keep passing: `python3 tools/rr.py check P6-02`
  prints `RESULT passed=61 failed=0` and `PASS`.
- `gdlint src/` must pass (config: `gdlintrc`).
- No `randf()` / `randi()` / `randomize()` / clock in `src/sim` or `src/ai`
  (determinism).
- Palette is fixed: riot pink `#FF2E91`, blitz lime `#B7F52B`, chalk `#F4F0E8`,
  ball `#36D9F2` (`docs/05-art-and-audio.md`); splash dark `#101116`.
- CC0 art only, recorded in `assets/LICENSES.md`.
- Layering: `src/sim` = rules (no Nodes), `src/ai` = reads sim, `src/view` =
  reads sim, draws, reads input. Sim coordinates: `Vector2(x, y)` is world
  `(X, Z)`; team 0 (human) attacks +y.

## Definition of done

- Menu centred and usable: every button clickable, correct labels, centred
  layout.
- Splash fully covers the screen with the dark background; the menu is hidden
  until the splash fades out.
- In-game render matches the concept-art direction (arena, skaters, palette).
- 61/61 tests pass; `gdlint src/` passes.
- Screenshots captured and visually checked against `docs/reference/` by a
  human/vision model — a passing test suite alone does not prove the game
  looks right.

## References and permissions

- `docs/reference/`: concept-overview.jpg, concept-arena.jpg,
  concept-characters.jpg, comic_cell_shaded_character_sheet.jpg — the visual
  target for this pass.
- `docs/05-art-and-audio.md`: palette and art/audio direction.
- `docs/04-gdscript-pitfalls.md`: must be read before writing GDScript.
- Existing view tests (`tests/test_view_*.gd`, `tests/test_hud.gd`): the
  pattern for headless node-property assertions (instantiate `main.tscn`,
  await physics frames, assert on node state). Read-only; `tests/` is locked.
- `assets/LICENSES.md`: the record of art provenance; CC0 only.
- `docs/idea.md`: the authoritative scope statement for this build.

## Decisions

1. Diagnose before fixing. The suspected causes in `docs/idea.md` (draw order,
   `visible = false` not stopping environment application, anchor unreliability)
   are treated as hypotheses; the research stage must reproduce each bug first.
2. Fix root causes rather than adding more viewport-relative workarounds on
   top of the existing HUD `_layout()` pattern, unless diagnosis shows the
   anchor behaviour is genuinely engine-level and unavoidable.
3. Presentation-only changes: no edits to `src/sim` rules or `src/ai` logic;
   the 61-test contract defines the behaviour that must not change.
4. New visual tests go in a new top-level folder outside `tests/`, following
   the existing headless assertion pattern.
5. Keep the `gl_compatibility` renderer and web target unchanged; this pass
   does not revisit platform choices.
6. Prefer fixing existing procedural/primitive rendering toward the concept
   art over importing new assets; any new asset must be CC0 and recorded in
   `assets/LICENSES.md`.

## Assumptions

Every gap closed without a human, with the conservative choice taken:

1. The reported bugs are real and reproducible in the current tree; the
   "current state" section of `docs/idea.md` (some render work has landed) is
   trusted as the baseline, and each bug is re-verified before fixing.
2. Splash background colour is opaque `#101116` full-screen, per `docs/idea.md`.
3. The menu is hidden during the splash phase and shown only after the splash
   fades out; fade timing is not specified, so a short, deterministic fade is
   assumed and kept reversible.
4. `docs/reference/` images are the visual target and may be inspected for
   comparison; they are reference data, not assets to copy verbatim.
5. The palette in `docs/05-art-and-audio.md` is authoritative over anything
   currently rendered.
6. "Anchors appear unreliable" is not yet a confirmed engine fact; the
   conservative assumption is that correct anchor/size setup in the scene can
   centre the menu, and the HUD workaround is left in place unless diagnosis
   proves otherwise (removing it would be a larger, riskier change).
7. New tests live in a new top-level folder (e.g. `viewtests/`); the exact
   name is chosen at implementation time and does not touch locked paths.
8. The web/GitHub Pages deployment continues to be a target platform; no new
   platform is added.
9. Fun, sound, feel, gamepad, and performance on real hardware stay unverified
   and out of scope; no claims are made about them.
10. Screenshot verification against `docs/reference/` is performed by a
    human/vision model after capture; automated tests alone are not accepted
    as visual proof.
11. No secrets, accounts, or network services are involved; nothing secret
    needs recording.
12. Budget/licence: CC0 only, no paid assets, no new dependencies beyond what
    the repo already pins.
