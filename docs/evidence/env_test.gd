extends Node

func _ready() -> void:
	# Test: does WorldEnvironment apply when parent Node3D is invisible?
	var world := Node3D.new()
	world.name = "World"
	add_child(world)

	var env_node := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#FF0000")
	env_node.environment = e
	world.add_child(env_node)

	await get_tree().physics_frame
	await get_tree().physics_frame

	# Check if environment is applied
	var vp := get_viewport()
	var vp_env: Environment = vp.environment_3d if vp else null
	print("TEST env before hide: ", vp_env != null, " bg=", vp_env.background_color if vp_env else "none")

	world.visible = false
	await get_tree().physics_frame
	await get_tree().physics_frame

	vp_env = vp.environment_3d if vp else null
	print("TEST env after hide: ", vp_env != null, " bg=", vp_env.background_color if vp_env else "none")

	get_tree().quit()
