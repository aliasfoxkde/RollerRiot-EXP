extends CanvasLayer

var score_label: Label
var clock_label: Label
var hold_bar: ProgressBar
var pause_menu: Panel
var banner: Label
var boost_bar: ProgressBar
var role_label: Label


func _ready() -> void:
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

	score_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	clock_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hold_bar.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	pause_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boost_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	role_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)


func _layout() -> void:
	# Top-center score plate with background
	score_label.position = Vector2(570, 15)
	score_label.size = Vector2(300, 60)
	score_label.add_theme_color_override("font_color", Color.WHITE)
	score_label.add_theme_color_override("font_outline_color", Color.BLACK)
	score_label.add_theme_constant_override("outline_size", 6)
	
	clock_label.position = Vector2(570, 75)
	clock_label.size = Vector2(300, 40)
	clock_label.add_theme_color_override("font_color", Color("#B7F52B"))
	clock_label.add_theme_color_override("font_outline_color", Color.BLACK)
	clock_label.add_theme_constant_override("outline_size", 4)
	
	# Right-side hold bar
	hold_bar.position = Vector2(1240, 380)
	hold_bar.size = Vector2(180, 24)
	
	# Center banner
	banner.position = Vector2(320, 140)
	banner.size = Vector2(800, 80)
	banner.add_theme_color_override("font_color", Color("#FF2E91"))
	banner.add_theme_color_override("font_outline_color", Color.BLACK)
	banner.add_theme_constant_override("outline_size", 8)
	
	# Bottom-center boost bar
	boost_bar.position = Vector2(620, 760)
	boost_bar.size = Vector2(200, 20)
	
	# Bottom-left role label
	role_label.position = Vector2(20, 760)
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