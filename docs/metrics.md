# Roller Riot — Success Metrics

## Overview

This document defines success metrics for all features, validation, and CLI tools in the Roller Riot project. Each metric is scored 0–10 with evidence. The goal is to hill-climb all metrics to 8/10 or better.

## Metric Categories

### 1. CLI Ergonomics (tools/rr.py, viewtests/run_unittest.py, scripts/check_web.js)

**Definition**: How well the CLI tools support headless automation, scripting, and agent use.

**Sub-metrics**:
- **Help & Discoverability**: Does `--help` exist? Are examples provided? Is documentation layered (top-level → subcommand)?
- **Non-interactive**: Can all operations be expressed as flags? No prompts, no arrow keys.
- **Error Messages**: Are errors actionable? Do they include example invocations?
- **Idempotency**: Is it safe to retry the same command? No duplicate side effects.
- **Dry-run**: Can destructive actions be previewed?
- **Predictable Structure**: Consistent command patterns (resource + verb).
- **Machine-useful Output**: Does success output include IDs, URLs, durations?

**Baseline Score**: 3/10

**Evidence**:
- `tools/rr.py`: No `--help` flag, no examples, no `--dry-run`, no `--json`. Prints `__doc__` on unknown command.
- `viewtests/run_unittest.py`: No `--help`, no examples. Usage in docstring only.
- `scripts/check_web.js`: Hardcoded URL, no flags, no examples.

**Hill-climb targets**:
- Add `--help` with examples to all CLIs
- Add actionable error messages with example invocations
- Add `--dry-run` for destructive operations
- Add `--json` for machine-readable output
- Document idempotency guarantees

---

### 2. Test Coverage & Verification

**Definition**: Are all features tested? Do tests catch regressions? Is verification honest?

**Sub-metrics**:
- **Unit Tests**: Are sim, AI, and view layers tested?
- **Integration Tests**: Do end-to-end scenarios pass?
- **Visual Tests**: Are screenshots captured and compared to reference?
- **Gate Checks**: Do lint, tests, and layering checks pass?
- **Evidence**: Is verification documented with commands and output?

**Baseline Score**: 8/10

**Evidence**:
- 61/61 tests pass (`python3 tools/rr.py check P6-02`)
- 18 viewtests pass (`python3 viewtests/run_unittest.py`)
- `gdlint src/` passes
- Evidence files exist: `docs/evidence/{visual-check,gate-check,layering-check,licenses-check}.md`
- Screenshots captured via shot tool

**Hill-climb targets**:
- Add tests for new features (concept-arena track, visual fidelity improvements)
- Ensure all new code has test coverage
- Keep evidence files up to date

---

### 3. Gameplay Completeness

**Definition**: Are all game mechanics implemented and working?

**Sub-metrics**:
- **Movement**: Acceleration, carving, braking, boost, collision
- **Ball**: Pickup, passing, interception, dropping
- **Contact**: Push, guard, evade, stun
- **Scoring**: Zone hold, goals, overtime
- **AI**: Team AI with role assignments
- **Match Flow**: Kickoff, goal celebration, restart

**Baseline Score**: 9/10

**Evidence**:
- All 61 tests pass, including movement, ball, contact, scoring, AI, and full match tests
- `test_full_match.gd`: Six AI matches with at least 12 goals in total
- Sim is deterministic and headless-testable

**Hill-climb targets**:
- None — gameplay is complete

---

### 4. Visual Fidelity

**Definition**: Does the game look like the concept art in `docs/reference/`?

**Sub-metrics**:
- **Art Style**: Comic-book cel-shaded look
- **Characters**: Rigged models with animations, team colors, outlines
- **Arena**: Track layout, stadium environment, signage, crowd
- **HUD**: Score plate, clock, minimap, boost bar, role label
- **Palette**: Riot pink, blitz lime, chalk, ball cyan

**Baseline Score**: 5/10

**Evidence**:
- Rigged GLB model loaded with 17 animations
- Toon shader applied for cell-shaded lighting
- Arena has floor, walls, zone markings, stands, crowd, signs, skyline
- HUD has score plate, clock, hold bar, boost bar, role label, minimap
- Palette matches reference: pink `#FF2E91`, lime `#B7F52B`, chalk `#F4F0E8`, ball `#36D9F2`

**Weaknesses**:
- Outlines only visible on primitive figure fallback, not rigged GLB model
- Toon shading subtle at gameplay distance
- Arena lacks environmental detail compared to reference (more crowd, banners, urban complexity)
- Missing bold, high-contrast comic-book aesthetic

**Hill-climb targets**:
- Add skeleton-aware outline meshes or post-process outline rendering
- Enhance arena with more environmental detail
- Increase toon shader contrast
- Add more dynamic animation poses

---

### 5. Deployment & Web Build

**Definition**: Is the game deployed and accessible?

**Sub-metrics**:
- **Web Export**: Does the game export to web?
- **GitHub Pages**: Is it deployed and live?
- **Browser Check**: Does it load without console errors?
- **Performance**: Does it run at 60 FPS?

**Baseline Score**: 8/10

**Evidence**:
- Live URL: https://aliasfoxkde.github.io/RollerRiot-EXP/
- GitHub Actions build and deploy succeeded
- `node scripts/check_web.js` → `PASS: no console errors`
- Game runs at 60 FPS in headless tests

**Hill-climb targets**:
- Measure actual performance on target hardware (especially web)
- Optimize if performance is poor

---

### 6. Documentation

**Definition**: Is the project well-documented?

**Sub-metrics**:
- **Architecture**: Is the layering documented?
- **Rules**: Are game mechanics documented?
- **Art**: Is the art direction documented?
- **Testing**: Is the testing process documented?
- **Evidence**: Are verification results documented?

**Baseline Score**: 8/10

**Evidence**:
- `docs/03-architecture.md`: Layering and file map
- `docs/02-rules.md`: Game mechanics
- `docs/05-art-and-audio.md`: Art direction and palette
- `docs/06-testing-and-done.md`: Testing process
- `docs/evidence/*.md`: Verification results

**Hill-climb targets**:
- Add `docs/metrics.md` (this file)
- Keep documentation up to date as features are added

---

### 7. Determinism & Layering

**Definition**: Is the sim deterministic? Are layers properly separated?

**Sub-metrics**:
- **Determinism**: No `randf()`, `randi()`, `randomize()`, or clock in `src/sim` or `src/ai`
- **Layering**: No `extends Node` in sim/ai, no view dependencies in sim/ai
- **Locked Files**: Are locked files unchanged?

**Baseline Score**: 9/10

**Evidence**:
- `src/sim/match_sim.gd` uses seeded `RandomNumberGenerator` instance
- No global random functions in sim/ai
- No Node inheritance in sim/ai
- No cross-layer dependencies
- Locked files unchanged (verified by `tools/rr.py verify`)

**Hill-climb targets**:
- None — determinism and layering are solid

---

### 8. Licensing

**Definition**: Are all assets properly licensed?

**Sub-metrics**:
- **CC0 Art**: Are all external assets CC0?
- **License Record**: Is licensing documented in `assets/LICENSES.md`?
- **No Infringement**: Are there any copyright or trademark issues?

**Baseline Score**: 9/10

**Evidence**:
- Only asset is `assets/models/skater.glb` (CC0, Quaternius)
- `assets/LICENSES.md` records the license
- No other external assets

**Hill-climb targets**:
- None — licensing is clean

---

## Summary

| Metric | Baseline | Target | Status |
|---|---|---|---|
| CLI Ergonomics | 3/10 | 8/10 | Hill-climb needed |
| Test Coverage | 8/10 | 8/10 | ✓ Met |
| Gameplay Completeness | 9/10 | 8/10 | ✓ Met |
| Visual Fidelity | 5/10 | 8/10 | Hill-climb needed |
| Deployment | 8/10 | 8/10 | ✓ Met |
| Documentation | 8/10 | 8/10 | ✓ Met |
| Determinism & Layering | 9/10 | 8/10 | ✓ Met |
| Licensing | 9/10 | 8/10 | ✓ Met |

**Overall**: 6/8 metrics met. CLI Ergonomics and Visual Fidelity need hill-climbing.

## Next Steps

1. **CLI Hill-climb**: Add `--help`, examples, actionable errors, `--dry-run`, `--json` to all CLIs
2. **Visual Fidelity Hill-climb**: Add outlines to rigged models, enhance arena detail, increase toon contrast
3. **Re-score**: After hill-climbing, re-score all metrics and verify all are ≥ 8/10
4. **Final verification**: Run full gate (`rr.py check P6-02`, `gdlint src/`, `python3 viewtests/run_unittest.py`, `node scripts/check_web.js`)
5. **Update FINAL-REPORT.md**: Document the hill-climb process and final scores