# P6-02: Load the model with a fallback

**Create or edit only:** `src/view/skater_view.gd`

If `ResourceLoader.exists("res://assets/models/skater.glb")`, instance it under `Skater%d` (feet at y=0, facing +Z, 1.8 m tall); else keep the primitive figure. Apply the toon material and team color to its meshes. All tests must pass both with and without the file.

## Done when

1. `python tools/rr.py check P6-02` prints `PASS P6-02`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P6-02`.
