extends Node3D

var sim: MatchSim
var human_id := 0
var paused := false
var seed_value := 1
var game_started := false

var world_view
var hud
var menu
var replay_system


func _ready() -> void:
	# Create menu first
	menu = load("res://src/view/menu.gd").new()
	menu.name = "Menu"
	add_child(menu)
	menu.start_game.connect(_on_start_game)
	menu.quit_game.connect(_on_quit_game)

	# Create game world (hidden until start)
	sim = MatchSim.new(seed_value)
	world_view = load("res://src/view/world_view.gd").new()
	world_view.name = "WorldView"
	world_view.visible = false
	add_child(world_view)
	var cam_script: Script = load("res://src/view/chase_camera.gd")
	var cam := Camera3D.new()
	cam.name = "Camera"
	cam.script = cam_script
	add_child(cam)
	hud = load("res://src/view/hud.gd").new()
	hud.name = "HUD"
	hud.visible = false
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
	var debug_overlay: CanvasLayer = load("res://src/view/debug_overlay.gd").new()
	debug_overlay.name = "DebugOverlay"
	add_child(debug_overlay)
	var powerup_system: Node = load("res://src/view/powerup_system.gd").new()
	powerup_system.name = "PowerUpSystem"
	add_child(powerup_system)
	replay_system = load("res://src/view/replay_system.gd").new()
	replay_system.name = "ReplaySystem"
	add_child(replay_system)


func _on_start_game() -> void:
	game_started = true
	# Apply selected track to arena
	if menu.selected_track:
		world_view.arena_view.apply_track(menu.selected_track)
		world_view.apply_track_sky(menu.selected_track.sky_color)
	world_view.visible = true
	hud.visible = true
	if replay_system:
		replay_system.start_recording()


func _on_quit_game() -> void:
	get_tree().quit()


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		paused = not paused
	if Input.is_action_just_pressed("restart") and sim.state.phase == MatchState.Phase.FINISHED:
		new_match()

	# Trigger replay on goal
	if Input.is_action_just_pressed("replay") and replay_system and not replay_system.replay_mode:
		replay_system.trigger_replay("goal")

	if not paused:
		if replay_system and replay_system.replay_mode:
			# Playback: advance replay, skip live sim
			replay_system.update_replay(delta)
		else:
			_update_human_id()
			sim.step({human_id: PlayerInput.build_command()})
			_auto_replay_triggers()
			# Record replay frames
			if replay_system and replay_system.recording:
				replay_system.record_frame(sim, delta)

	_render_world(delta)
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
	var powerup_system: Node = get_node_or_null("PowerUpSystem")
	if powerup_system:
		powerup_system.update(sim, delta)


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


func _auto_replay_triggers() -> void:
	if not replay_system:
		return
	var want := ""
	for ev in sim.events:
		if ev.type == "finished":
			want = "win"
		elif ev.type == "goal" and want == "":
			want = "goal"
	if want != "":
		replay_system.trigger_replay(want)


func _render_world(delta: float) -> void:
	if replay_system and replay_system.replay_mode:
		var frame: ReplaySystem.ReplayFrame = replay_system.get_current_frame()
		if frame:
			world_view.update_replay(frame)
			return
	world_view.update(sim, human_id, delta)


func new_match() -> void:
	seed_value += 1
	sim = MatchSim.new(seed_value)
	human_id = 0
	paused = false

	# Start recording replay
	if replay_system:
		replay_system.start_recording()