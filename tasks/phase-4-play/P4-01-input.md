# P4-01: Input mapping

**Create or edit only:** `src/view/player_input.gd`

**Acceptance tests (locked, read them first):** `tests/test_input_map.gd`

## `class_name PlayerInput`, `static func build_command() -> PlayerCommand`
The camera looks toward sim +y, so **screen right is sim -x**.
- `x = strength(move_right) - strength(move_left)`, `y = strength(move_forward) - strength(move_back)`
- `move = Vector2(-x, y).limit_length(1.0)`
- `boost`, `brake`: `Input.is_action_pressed`
- `do_push`, `do_pass`, `do_evade`: `Input.is_action_just_pressed` of `push`, `pass`, `evade`

## Done when

1. `python tools/rr.py check P4-01` prints `PASS P4-01`.
2. Run `python tools/rr.py done P4-01`, then commit.
