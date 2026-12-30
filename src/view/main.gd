extends Node3D

var sim: MatchSim
var human_id := 0
var paused := false
var seed_value := 1

var world_view
var hud


func _ready() -> void:
	sim = MatchSim.new(seed_value)
	world_view = load("res://src/view/world_view.gd").new()
	world_view.name = "WorldView"
	add_child(world_view)
	var cam_script: Script = load("res://src/view/chase_camera.gd")
	var cam := Camera3D.new()
	cam.name = "Camera"
	cam.script = cam_script
	add_child(cam)
	hud = load("res://src/view/hud.gd").new()
	hud.name = "HUD"
	add_child(hud)
	var effects: Node3D = load("res://src/view/effects.gd").new()
	effects.name = "Effects"
	add_child(effects)
	var audio: Node = load("res://src/view/audio.gd").new()
	audio.name = "Audio"
	add_child(audio)
	var settings: Node = load("res://src/view/settings.gd").new()
	settings.name = "Settings"
	add_child(settings)
	var minimap: Control = load("res://src/view/minimap.gd").new()
	minimap.name = "Minimap"
	minimap.position = Vector2(1440 - 170, 810 - 270)
	hud.add_child(minimap)


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		paused = not paused
	if Input.is_action_just_pressed("restart") and sim.state.phase == MatchState.Phase.FINISHED:
		new_match()
	if not paused:
		_update_human_id()
		sim.step({human_id: PlayerInput.build_command()})
	world_view.update(sim, human_id, delta)
	hud.update(sim, human_id, paused)
	var effects := get_node_or_null("Effects")
	if effects:
		effects.update(sim, delta)
	var audio := get_node_or_null("Audio")
	if audio:
		audio.update(sim)
	var minimap: Control = hud.get_node_or_null("Minimap")
	if minimap:
		minimap.sim = sim
		minimap.human_id = human_id


func _update_human_id() -> void:
	if sim.ball.mode == BallState.Mode.CARRIED and sim.skaters[sim.ball.carrier].team == 0:
		human_id = sim.ball.carrier
	elif Input.is_action_just_pressed("switch_player"):
		var best := -1
		var best_dist := INF
		for s: SkaterState in sim.skaters:
			if s.team != 0 or s.id == human_id:
				continue
			var d := s.pos.distance_to(sim.ball.pos)
			if d < best_dist:
				best_dist = d
				best = s.id
		if best != -1:
			human_id = best


func new_match() -> void:
	seed_value += 1
	sim = MatchSim.new(seed_value)
	human_id = 0
	paused = false