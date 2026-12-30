extends "res://tests/test_case.gd"
## The camera looks toward +y (world +Z), so screen-right is sim -x.


func _release() -> void:
	for a in ["move_forward", "move_back", "move_left", "move_right", "boost", "brake"]:
		Input.action_release(a)


func test_keys_map_to_screen_directions() -> void:
	_release()
	Input.action_press("move_forward")
	check(PlayerInput.build_command().move.y > 0.9, "forward is +y")
	_release()
	Input.action_press("move_right")
	check(PlayerInput.build_command().move.x < -0.9, "screen right is sim -x")
	_release()
