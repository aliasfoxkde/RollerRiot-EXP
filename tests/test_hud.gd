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


func test_hud_shows_score_clock_hold_and_pause() -> void:
	await _boot()
	for n in ["ScoreLabel", "ClockLabel", "HoldBar", "PauseMenu"]:
		check(_find(n) != null, "missing HUD node " + n)
		if _find(n) == null:
			return
	main.sim.ai_enabled = false
	main.sim.state.score[0] = 2
	main.sim.state.score[1] = 1
	main.sim.state.clock = 65.2
	main.sim.state.hold = 1.25
	await _frames(2)
	check_eq(_find("ScoreLabel").text, "2 - 1", "score format")
	check_eq(_find("ClockLabel").text, "1:06", "clock rounds up, m:ss")
	check_near(_find("HoldBar").value, 0.5, 0.01, "hold bar is 0..1")
	check(not _find("PauseMenu").visible, "hidden while playing")
