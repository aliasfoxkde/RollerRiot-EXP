# P4-05: Which skater you control

**Create or edit only:** `src/view/main.gd`

**Acceptance tests (locked, read them first):** `tests/test_view_switch.gd`

## Before each sim step
- If team 0 carries the ball, `human_id` = the carrier.
- Otherwise on `switch_player` (just pressed): `human_id` = the OTHER team-0 skater nearest the ball.

## Done when

1. `python tools/rr.py check P4-05` prints `PASS P4-05`.
2. Run `python tools/rr.py done P4-05`, then commit.
