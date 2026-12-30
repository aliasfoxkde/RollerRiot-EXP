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


func test_pause_freezes_the_sim() -> void:
	await _boot()
	await _tap("pause")
	check(main.paused, "paused")
	var t: int = main.sim.tick
	await _frames(10)
	check_eq(main.sim.tick, t, "no ticks while paused")
	await _tap("pause")
	await _frames(5)
	check(main.sim.tick > t, "resumes")


func test_restart_only_after_the_match_ends() -> void:
	await _boot()
	var first = main.sim
	await _tap("restart")
	check(main.sim == first, "ignored during a match")
	main.sim.state.phase = MatchState.Phase.FINISHED
	await _tap("restart")
	check(main.sim != first, "new match")
	check_eq(main.sim.state.score, [0, 0], "fresh score")
