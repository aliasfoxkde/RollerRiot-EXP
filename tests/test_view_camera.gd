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


func test_camera_looks_toward_the_attack_end_and_follows() -> void:
	await _boot()
	var cam: Camera3D = _find("Camera")
	check(cam != null, "a Camera3D named Camera")
	if cam == null:
		return
	main.sim.ai_enabled = false
	main.sim.state.phase = MatchState.Phase.PLAY
	main.sim.skaters[main.human_id].pos = Vector2(8, -5)
	await _frames(90)
	var forward := -cam.global_transform.basis.z
	check(forward.z > 0.5 and absf(forward.x) < 0.2, "fixed heading toward +Z, got %s" % forward)
	check(absf(cam.global_position.x - 8.0) < 2.0, "follows sideways")
	check(cam.global_position.z < -5.0 and cam.global_position.y > 4.0, "behind and above")
