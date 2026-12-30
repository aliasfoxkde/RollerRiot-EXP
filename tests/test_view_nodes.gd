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


func test_skater_and_ball_nodes_follow_the_sim() -> void:
	await _boot()
	main.sim.ai_enabled = false
	main.sim.state.phase = MatchState.Phase.PLAY
	main.sim.skaters[7].pos = Vector2(3, 4)
	main.sim.ball.pos = Vector2(-5, 6)
	await _frames(20)
	var n := _find("Skater7")
	check(n != null and _find("Ball") != null, "nodes Skater0..Skater9 and Ball exist")
	if n == null or _find("Ball") == null:
		return
	check(Vector2(n.position.x, n.position.z).distance_to(Vector2(3, 4)) < 0.5, "skater node at sim position")
	var b: Node3D = _find("Ball")
	check(Vector2(b.position.x, b.position.z).distance_to(Vector2(-5, 6)) < 0.5, "ball node at sim position")
