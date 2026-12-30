extends CanvasLayer

var score_plate: Panel
var score_label: Label
var clock_label: Label
var target_label: Label
var hold_bar: ProgressBar
var pause_menu: Panel
var banner: Label
var boost_bar: ProgressBar
var role_label: Label


func _ready() -> void:
	# Top-center score plate with team colors
	score_plate = Panel.new()
	score_plate.name = "ScorePlate"
	add_child(score_plate)

	score_label = Label.new()
	score_label.name = "ScoreLabel"
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 40)
	add_child(score_label)

	clock_label = Label.new()
	clock_label.name = "ClockLabel"
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_label.add_theme_font_size_override("font_size", 28)
	add_child(clock_label)

	target_label = Label.new()
	target_label.name = "TargetLabel"
	target_label.text = "FIRST TO %d" % SimConfig.TARGET_SCORE
	target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target_label.add_theme_font_size_override("font_size", 16)
	add_child(target_label)

	hold_bar = ProgressBar.new()
	hold_bar.name = "HoldBar"
	hold_bar.max_value = 1.0
	hold_bar.step = 0.0
	hold_bar.show_percentage = false
	add_child(hold_bar)

	pause_menu = Panel.new()
	pause_menu.name = "PauseMenu"
	var pl := Label.new()
	pl.text = "PAUSED\n\nWASD move\nShift boost\nC brake\nQ push\nE pass\nSpace evade\nTab switch\nR restart (after match)\nEsc pause"
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pl.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_menu.add_child(pl)
	add_child(pause_menu)

	banner = Label.new()
	banner.name = "Banner"
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size", 56)
	add_child(banner)

	boost_bar = ProgressBar.new()
	boost_bar.name = "BoostBar"
	boost_bar.max_value = SimConfig.BOOST_MAX
	boost_bar.step = 1.0
	boost_bar.show_percentage = false
	add_child(boost_bar)

	role_label = Label.new()
	role_label.name = "RoleLabel"
	role_label.add_theme_font_size_override("font_size", 24)
	add_child(role_label)


func _layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	var cx := vp.x * 0.5
	
	# Top-center score plate: [pink score] [clock] [lime score]
	var plate_w := 360.0
	var plate_h := 70.0
	score_plate.position = Vector2(cx - plate_w * 0.5, 12)
	score_plate.size = Vector2(plate_w, plate_h)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.063, 0.067, 0.086, 0.85)
	sb.set_corner_radius_all(8)
	score_plate.add_theme_stylebox_override("panel", sb)
	
	# Score label: "2 - 1" centered in plate
	score_label.position = Vector2(cx - plate_w * 0.5, 18)
	score_label.size = Vector2(plate_w, 44)
	score_label.add_theme_color_override("font_color", Color.WHITE)
	score_label.add_theme_color_override("font_outline_color", Color.BLACK)
	score_label.add_theme_constant_override("outline_size", 6)
	
	# Clock label below score
	clock_label.position = Vector2(cx - plate_w * 0.5, 52)
	clock_label.size = Vector2(plate_w, 28)
	clock_label.add_theme_color_override("font_color", Color("#B7F52B"))
	clock_label.add_theme_color_override("font_outline_color", Color.BLACK)
	clock_label.add_theme_constant_override("outline_size", 4)
	
	# Target label ("FIRST TO 5") below clock
	target_label.position = Vector2(cx - plate_w * 0.5, 84)
	target_label.size = Vector2(plate_w, 20)
	target_label.add_theme_color_override("font_color", Color("#F4F0E8"))
	target_label.add_theme_color_override("font_outline_color", Color.BLACK)
	target_label.add_theme_constant_override("outline_size", 3)
	
	# Right-side hold bar
	hold_bar.position = Vector2(vp.x - 200, vp.y * 0.47)
	hold_bar.size = Vector2(180, 24)
	
	# Center banner
	banner.position = Vector2(cx - 400, 140)
	banner.size = Vector2(800, 80)
	banner.add_theme_color_override("font_color", Color("#FF2E91"))
	banner.add_theme_color_override("font_outline_color", Color.BLACK)
	banner.add_theme_constant_override("outline_size", 8)
	
	# Bottom-center boost bar
	boost_bar.position = Vector2(cx - 100, vp.y - 50)
	boost_bar.size = Vector2(200, 20)
	
	# Bottom-left role label
	role_label.position = Vector2(20, vp.y - 50)
	role_label.size = Vector2(300, 40)
	role_label.add_theme_color_override("font_color", Color.WHITE)
	role_label.add_theme_color_override("font_outline_color", Color.BLACK)
	role_label.add_theme_constant_override("outline_size", 4)




func update(sim: MatchSim, human_id: int, paused: bool) -> void:
	if not score_label:
		return
	_layout()
	score_label.text = "%d - %d" % [sim.state.score[0], sim.state.score[1]]
	var secs := int(ceil(sim.state.clock))
	clock_label.text = "%d:%02d" % [int(secs / 60.0), secs % 60]
	hold_bar.value = sim.state.hold / SimConfig.HOLD_SECONDS
	hold_bar.visible = sim.state.hold > 0
	pause_menu.visible = paused
	boost_bar.value = sim.skaters[human_id].boost
	role_label.text = SimConfig.ROLE_NAMES[sim.skaters[human_id].role]
	
	# Show replay indicator
	var main := get_parent()
	var replay_system: Node = main.get_node_or_null("ReplaySystem")
	if replay_system and replay_system.replay_mode:
		banner.text = "REPLAY"
		banner.visible = true
		return
	
	match sim.state.phase:
		MatchState.Phase.KICKOFF:
			banner.text = "KICKOFF %d" % int(ceil(sim.state.phase_time))
			banner.visible = true
		MatchState.Phase.GOAL:
			banner.text = "GOAL!"
			banner.visible = true
		MatchState.Phase.FINISHED:
			var w := "Riot" if sim.state.score[0] > sim.state.score[1] else ("Blitz" if sim.state.score[1] > sim.state.score[0] else "Draw")
			banner.text = "%s wins!  R to restart" % w
			banner.visible = true
		_:
			banner.text = "OVERTIME" if sim.state.overtime else ""
			banner.visible = sim.state.overtime