extends Node
## Power-up system for Roller Riot
## Spawns power-ups at random locations, handles collection and effects

class_name PowerUpSystem

var powerups: Array[PowerUp] = []
var spawn_timer := 0.0
var spawn_interval := 10.0  # Spawn a power-up every 10 seconds
var max_powerups := 3


func _init() -> void:
	pass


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