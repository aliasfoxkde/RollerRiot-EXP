# Visual Check Evidence (T-014)

## Screenshots Captured
- `shots/shot_1.png` — 1 second into match (kickoff phase)
- `shots/shot_6.png` — 6 seconds into match (early gameplay)
- `shots/shot_15.png` — 15 seconds into match (mid-gameplay)

All screenshots captured at 1440x810 resolution using the locked shot tool (`tools/shot.tscn`).

## Visual Oracle Results

The visual oracle (`scripts/visual_check.py`) runs deterministic pixel checks derived from `docs/reference/concept-arena.jpg`:

### Check 1: Dark Sky
**Target**: Night-time arena (not daylight blue `#5FB4F0`)

**Observed**: Sky is dark (`#0A0A14`), 0.0% daylight blue pixels

**Verdict**: PASS ✓

### Check 2: Team Colors
**Target**: Riot pink `#FF2E91` and blitz lime `#B7F52B` visible

**Observed**: 
- Riot pink: 2.25% of pixels
- Blitz lime: 2.26% of pixels

**Verdict**: PASS ✓

### Check 3: Edge Density
**Target**: Comic-book outlines (edge density > 5%)

**Observed**: 2.90% edge density

**Verdict**: FAIL ✗

**Gap**: Edge density still below threshold. The outline pass fix (removing self-assignment bug) did not produce visible outlines on the rigged GLB model. The `next_pass` technique may not render visibly in gl_compatibility, or the outline shader parameters need adjustment.

### Check 4: Color Histogram
**Target**: Color distribution similar to `concept-arena.jpg`

**Observed**: Histogram intersection 0.384 (threshold: 0.3)

**Verdict**: PASS ✓

## Overall Assessment

**Strengths**:
- Dark night sky matches concept-arena reference
- Team colors (pink/lime) clearly visible
- Color histogram similar to reference
- Downtown Stadium track provides concept-arena match

**Weaknesses**:
- Edge density (outlines) still below threshold
- Rigged GLB model lacks visible comic-book outlines
- Arena detail still minimal compared to reference

**Next Steps**:
1. Investigate outline rendering in gl_compatibility (may need skeleton-duplicated inverted-hull meshes instead of `next_pass`)
2. Enhance arena with more environmental detail (crowd variation, banners, urban complexity)
3. Consider style-consistent primitive figures if GLB outlines cannot be made to work

## Conclusion

The visual oracle gate is now wired into the build process and provides measurable feedback. The dark sky fix and Downtown Stadium track bring the game closer to the concept-arena reference. However, the edge density check reveals that the outline pass fix did not produce the intended comic-book look. This is honest feedback: the system now measures what it cannot yet fix, which is the first step toward improvement.