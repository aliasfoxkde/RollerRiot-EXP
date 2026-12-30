extends "res://tests/test_case.gd"


func test_main_scene_loads() -> void:
	var path := "res://src/view/main.tscn"
	check(ResourceLoader.exists(path), "src/view/main.tscn must exist")
	if not ResourceLoader.exists(path):
		return
	var main = load(path).instantiate()
	add_child(main)
	await get_tree().physics_frame
	check(main is Node3D, "root of main.tscn must be a Node3D")


func test_input_actions_exist() -> void:
	for a in ["move_forward", "move_back", "move_left", "move_right", "boost", "brake", "push", "pass", "evade", "switch_player", "pause", "restart"]:
		check(InputMap.has_action(a), "missing input action " + a)
