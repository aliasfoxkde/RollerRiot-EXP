extends Node
## Test for world and arena palette migration (T-007).
## Verifies world_view.gd and arena_view.gd parse and use Palette constants.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func test_palette_world() -> void:
	var palette_script := load("res://src/view/palette.gd")
	check(palette_script != null, "palette.gd failed to load")
	if palette_script == null:
		return

	# Both view scripts must parse cleanly (can_instantiate is false on parse failure)
	var world_script := load("res://src/view/world_view.gd")
	check(world_script != null and world_script.can_instantiate(), "world_view.gd failed to parse")
	if world_script == null or not world_script.can_instantiate():
		return

	var arena_script := load("res://src/view/arena_view.gd")
	check(arena_script != null and arena_script.can_instantiate(), "arena_view.gd failed to parse")
	if arena_script == null or not arena_script.can_instantiate():
		return

	# Instantiate world_view in the tree so _ready() builds the scene
	var world_instance: Node3D = world_script.new()
	add_child(world_instance)
	await get_tree().process_frame

	# Environment background must be Palette.SKY
	var env: WorldEnvironment = null
	for child in world_instance.get_children():
		if child is WorldEnvironment:
			env = child
			break
	check(env != null, "WorldEnvironment not found in world_view")
	if env != null:
		check_eq(env.environment.background_color, palette_script.SKY, "background color should be Palette.SKY")

	# The pivot ring must be Palette.CHALK
	var ring: MeshInstance3D = null
	for child in world_instance.get_children():
		if child is MeshInstance3D:
			var mat := child.material_override as StandardMaterial3D
			if mat != null and mat.albedo_color == palette_script.CHALK:
				ring = child
				break
	check(ring != null, "chalk-coloured ring mesh not found in world_view")

	# The ball must be Palette.BALL
	var ball_node: Node3D = world_instance.get_node_or_null("Ball")
	check(ball_node != null, "Ball node not found")
	if ball_node != null:
		var ball_mesh: MeshInstance3D = null
		for child in ball_node.get_children():
			if child is MeshInstance3D:
				ball_mesh = child
				break
		check(ball_mesh != null, "Ball mesh not found")
		if ball_mesh != null:
			var mat := ball_mesh.material_override as StandardMaterial3D
			check(mat != null, "Ball material not found")
			if mat != null:
				check_eq(mat.albedo_color, palette_script.BALL, "ball color should be Palette.BALL")

	world_instance.queue_free()