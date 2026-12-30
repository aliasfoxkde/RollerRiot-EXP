# P4-04: Chase camera

**Create or edit only:** `src/view/main.gd`, `src/view/chase_camera.gd`

**Acceptance tests (locked, read them first):** `tests/test_view_camera.gd`

## `chase_camera.gd extends Camera3D`, node name `Camera`
- Fixed heading: it always looks toward world +Z. It does not rotate with the skater.
- Wanted position: `Vector3(h.x, 9.0, h.y - 12.0)` where `h` is the human skater's sim position.
- Move there with `position = position.lerp(wanted, 1.0 - exp(-8.0 * delta))`; snap on the first frame.
- `look_at(Vector3(position.x, 0, position.z + 18.0))`
- Call `make_current()`.

## Done when

1. `python tools/rr.py check P4-04` prints `PASS P4-04`.
2. Run `python tools/rr.py done P4-04`, then commit.
