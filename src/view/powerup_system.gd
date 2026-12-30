extends Node3D
## Power-up system for Roller Riot
## Spawns power-ups at random locations, handles collection and effects

class_name PowerUpSystem

var powerups: Array[PowerUp] = []
var spawn_timer := 0.0
var spawn_interval := 10.0  # Spawn a power-up every 10 seconds
var max_powerups := 3
var powerup_nodes: Dictionary = {}  # powerup -> MeshInstance3D


func _init() -> void:
	pass


func _powerup_color(type: String) -> Color:
	match type:
		"speed":
			return Color("#FF6B35")
		"shield":
			return Color("#36D9F2")
		"magnet":
			return Color("#FFD700")
	return Color.WHITE


func _create_powerup_visual(powerup: PowerUp) -> void:
	var node := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.4
	sphere.height = 0.8
	node.mesh = sphere
	node.position = Vector3(powerup.pos.x, 0.8, powerup.pos.y)
	var mat := StandardMaterial3D.new()
	var col := _powerup_color(powerup.type)
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 3.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.8
	node.material_override = mat
	add_child(node)
	powerup_nodes[powerup] = node
	
	# Pulsing animation
	var tween := create_tween()
	tween.set_loops()
	tween.tween_property(node, "scale", Vector3(1.2, 1.2, 1.2), 0.5)
	tween.tween_property(node, "scale", Vector3(1.0, 1.0, 1.0), 0.5)


func update(sim: MatchSim, delta: float) -> void:
	spawn_timer += delta
	
	# Spawn new power-ups
	if spawn_timer >= spawn_interval and powerups.size() < max_powerups:
		spawn_timer = 0.0
		_spawn_powerup(sim)
	
	# Check for collection
	for powerup in powerups:
		if powerup.collected:
			continue
		for skater in sim.skaters:
			var dist: float = skater.pos.distance_to(powerup.pos)
			if dist < 1.5:  # Collection radius
				_collect_powerup(sim, powerup, skater)
	
	# Remove collected power-ups
	for powerup in powerups:
		if powerup.collected and powerup_nodes.has(powerup):
			var node: MeshInstance3D = powerup_nodes[powerup]
			node.queue_free()
			powerup_nodes.erase(powerup)
	powerups = powerups.filter(func(p): return not p.collected)


func _spawn_powerup(sim: MatchSim) -> void:
	var pos := Vector2(
		randf_range(-SimConfig.HALF_WIDTH + 2.0, SimConfig.HALF_WIDTH - 2.0),
		randf_range(-SimConfig.HALF_LENGTH + 2.0, SimConfig.HALF_LENGTH - 2.0)
	)
	
	var types := ["speed", "shield", "magnet"]
	var type: String = types[randi() % types.size()]
	
	var powerup := PowerUp.new()
	powerup.pos = pos
	powerup.type = type
	powerup.collected = false
	powerups.append(powerup)
	_create_powerup_visual(powerup)


func _collect_powerup(sim: MatchSim, powerup: PowerUp, skater: SkaterState) -> void:
	powerup.collected = true
	
	match powerup.type:
		"speed":
			skater.boost = min(skater.boost + 50.0, SimConfig.BOOST_MAX)
		"shield":
			# TODO: Implement shield effect
			pass
		"magnet":
			# TODO: Implement magnet effect
			pass


class PowerUp:
	var pos: Vector2
	var type: String
	var collected: bool