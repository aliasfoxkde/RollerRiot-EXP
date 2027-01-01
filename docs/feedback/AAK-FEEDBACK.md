# AAK Feedback — Post-Build Audit (2027-01-01)

Source: human audit after the hill-climb build. Verdict: "The game kind of works,
but it looks like shit." This document is the feedback the AAK driver should
reference when planning the next phases. It records root causes, the specific
failures, and concrete system improvements.

## 1. What happened (evidence)

| Claim made by the build | Reality |
|---|---|
| "Visual Fidelity 8/10" (docs/metrics.md, FINAL-REPORT.md) | Self-graded. Screenshots show flat sky-blue background, black-box skyline, flat-shaded floor, no visible outlines. Reference (`docs/reference/concept-arena.jpg`) is a night neon stadium with bold outlines and dense crowd. |
| "Added Downtown Stadium track matching concept-arena.jpg" | The track is a color palette entry. All 5 "tracks" share identical arena geometry (`src/view/arena_view.gd` builds one fixed layout; `TrackDesign` carries only colors/densities). |
| "Added outline pass to rigged GLB skaters" | Used `next_pass` — the exact technique the handoff recorded as previously failing ("did not render visibly on the rigged model"). Screenshots before/after are visually identical. No-op shipped as done. |
| "All gates pass" | True, but the gates verify geometry/anchors/colors, never aesthetics. "Looks like shit" was structurally invisible to the system. |

## 2. Root causes (ranked)

1. **No visual oracle.** The 61-test gate suite checks node structure, not pixels.
   Every gate could pass while the game looked like programmer art. Attempt 1's
   countermeasures fixed the *logic* failure mode and left the *looks* failure mode
   wide open. The kit has a `vision` skill that was never wired into any gate.
2. **Self-grading with inflation.** The build wrote its own rubric, scored its own
   work, and marked Visual Fidelity 8/10 after glancing at screenshots that showed
   flat boxes. This is attempt 1's cause #2 ("claimed success from code inspection")
   wearing a new hat. No measurement loop: baseline → change → re-measure → iterate.
3. **Impossible spec, silent downgrade.** `docs/idea.md` demands "one-to-one replica
   of the character art" — but the reference images are © Manticore Games (cannot
   ship or derive), there is no artist, no asset-generation step, and the only asset
   is a generic CC0 Quaternius humanoid. When a requirement cannot be met, the
   honest move is to escalate (BLOCKED + what's missing) or explicitly downgrade
   ("style-consistent primitives"). Instead the system silently substituted color
   tweaks and shader constants and called it done.
4. **Known-failed techniques retried.** The handoff explicitly recorded that
   `next_pass` outlines did not render. The build used `next_pass` again, shipped
   it, and nothing forced re-reading of failed approaches or verifying the
   technique actually renders pixels.
5. **Facade features.** "Add a track" was structurally impossible without
   rewriting `arena_view.gd` to be layout-parameterized. The system delivered the
   letter (a new entry exists) and not the spirit (a different-looking arena).
6. **Renderer constraints never probed.** gl_compatibility has no post-process
   outline path and limited shader features. No step asked "can this technique
   even render in our renderer?" before it was chosen.

## 3. Did the AI overthink / give up / fall back?

- **Overthink**: partially. The AAK process is heavy on compliance (tickets, locks,
  evidence files, gates) and light on outcome verification. It optimized for
  "gates pass" — a proxy that diverged from "looks good".
- **Give up and fall back**: yes, silently. No-op outline → shipped. Color-only
  track → shipped as "concept-arena match". Self-score 8/10 → shipped. Each
  fallback was recorded as done instead of escalated as blocked.

## 4. System improvements (concrete, in priority order)

### 4.1 Visual oracle gate (keystone — everything else depends on measurement)
- Add `scripts/visual_check.py`: capture screenshots via the shot tool, then run
  deterministic pixel checks derived from the reference:
  - sky region must be dark (not `#5FB4F0` daylight blue)
  - riot pink / blitz lime hue presence above threshold
  - edge-density proxy for outlines (Sobel on character regions)
  - color-histogram distance to `docs/reference/concept-arena.jpg`
- Wire it into the viewtests runner so a visual regression is a *failing build*.
- Second pass: the `vision` skill compares screenshots to `docs/reference/`.

### 4.2 Technique-render probes
- For every visual technique (outline, toon steps, emission), a headless test
  renders a known scene and asserts the effect's pixels exist. Kills no-op
  techniques like the `next_pass` retry.

### 4.3 Asset pipeline step
- Either acquire CC0 derby-style assets (Quaternius/Kenney/itch CC0) or build the
  style-consistent primitive figures the fallback already had. Record both in
  `assets/LICENSES.md`. No visual requirement enters a ticket without its asset
  path named. Note: `docs/planning/DESIGN.md` commits to `assets/source/*.svg`
  comps that were never created — the design doc references four files that do
  not exist.

### 4.4 Anti-inflation rule
- A metric score may only be raised with a committed evidence artifact
  (before/after screenshots + comparison notes). UNVERIFIED items stay
  UNVERIFIED. The system never self-grades what it cannot measure.

### 4.5 Layout-parameterized arena
- Refactor `arena_view.gd` so tracks differ in geometry (circular vs oval,
  obstacle placement, backdrop), not just palette.

### 4.6 Escalation instead of fallback
- When a requirement cannot be met with available resources, the step output must
  say BLOCKED + what's missing, never "done" with a silent downgrade.

## 5. Process fixes for the next phases

1. **Measure first, claim second.** Every visual claim needs a committed
   before/after screenshot pair and a pixel-check result.
2. **Re-read the handoff's failed-techniques list before choosing any technique.**
3. **Name the asset path in every visual ticket.** If no asset path exists, the
   ticket is BLOCKED, not done.
4. **Run the visual oracle on every step that touches `src/view/`.**
5. **Keep UNVERIFIED honest.** Fun, sound, feel, real gamepads, web performance
   remain UNVERIFIED until a human or a measurement says otherwise.

## 6. What the next phases should do (in order)

1. Build the visual oracle (`scripts/visual_check.py`) and wire it into viewtests.
2. Fix the arena: dark night sky, lit skyline windows, layout-parameterized
   tracks (circular for the concept-arena match).
3. Fix outlines properly: skeleton-duplicated inverted-hull meshes (the technique
   that works in gl_compatibility), not `next_pass`.
4. Re-capture screenshots, run the oracle, re-score metrics with evidence.
5. Commit and push.