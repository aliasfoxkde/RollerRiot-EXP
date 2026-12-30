extends "res://tests/test_case.gd"


func _release() -> void:
	for a in ["move_forward", "move_back", "move_left", "move_right", "boost", "brake"]:
		Input.action_release(a)


func test_holding_forward_moves_the_human_skater() -> void:
	_release()
	var main = load("res://src/view/main.tscn").instantiate()
	add_child(main)
	await get_tree().physics_frame
	main.sim.state.phase = MatchState.Phase.PLAY
	var id: int = main.human_id
	var start: float = main.sim.skaters[id].pos.y
	Input.action_press("move_forward")
	for i in 40:
		await get_tree().physics_frame
	check(main.sim.skaters[id].pos.y > start + 2.0, "the AI must not overwrite human input")
	_release()
