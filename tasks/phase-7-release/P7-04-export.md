# P7-04: Export builds

**Create or edit only:** `export_presets.cfg`

Human installs Godot export templates for 4.7.2 and creates Windows and Linux presets only (desktop). Keep the Web preset from P4-09 exactly as it is; do not remove or change it. Export outside the source folder. Do not commit binaries. Exclude `tests/` and `tools/` from the export. Human check: the exported desktop build runs a full match.

## Done when

1. `python tools/rr.py check P7-04` prints `PASS P7-04`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P7-04`.
