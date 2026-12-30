extends "res://tests/test_case.gd"


var main


func _boot() -> void:
	for a in ["move_forward", "move_back", "move_left", "move_right", "switch_player", "pause", "restart"]:
		Input.action_release(a)
	main = load("res://src/view/main.tscn").instantiate()
	add_child(main)
	await _frames(2)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _find(node_name: String) -> Node:
	return main.find_child(node_name, true, false)


func test_control_jumps_to_your_carrier() -> void:
	await _boot()
	main.sim.ai_enabled = false
	main.sim.state.phase = MatchState.Phase.PLAY
	Ball.give(main.sim.ball, main.sim.skaters[3])
	await _frames(3)
	check_eq(main.human_id, 3, "you control the carrier")


func test_switch_picks_the_teammate_nearest_the_ball() -> void:
	await _boot()
	main.sim.ai_enabled = false
	main.sim.state.phase = MatchState.Phase.PLAY
	main.sim.ball.pos = Vector2(10, 0)
	main.sim.skaters[4].pos = Vector2(7, 0)
	await _tap("switch_player")
	check_eq(main.human_id, 4, "nearest teammate")
