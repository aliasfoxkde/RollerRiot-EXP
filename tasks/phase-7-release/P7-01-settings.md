# P7-01: Settings that persist

**Create or edit only:** `src/view/settings.gd`

Master and effects volume, reduce motion, match length. Save with `ConfigFile` to `user://settings.cfg`. Match length must be passed into the sim as a value; do not edit `SimConfig` at runtime. Human check: change, quit, reopen.

## Done when

1. `python tools/rr.py check P7-01` prints `PASS P7-01`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P7-01`.
