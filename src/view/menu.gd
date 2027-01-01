extends Control

signal start_game
signal quit_game

const SPLASH_SECONDS := 2.0
const FADE_SECONDS := 0.4
const SHOT_THRESHOLD := 1.0

var splash_timer := 0.0
var in_menu := true
var splash_fading := false
var selected_track: TrackSystem.TrackDesign
var track_menu_ref


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_splash()
	_build_menu()


func _build_splash() -> void:
	var splash := ColorRect.new()
	splash.name = "Splash"
	splash.color = Color("#101116")
	splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(splash)

	var title := Label.new()
	title.name = "Title"
	title.text = "ROLLER RIOT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 96)
	title.modulate = Color("#FF2E91")
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash.add_child(title)

	var subtitle := Label.new()
	subtitle.name = "Subtitle"
	subtitle.text = "5v5 Roller Derby Arena"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 32)
	subtitle.modulate = Color("#B7F52B")
	subtitle.position = Vector2(0, 250)
	subtitle.size = Vector2(1440, 60)
	splash.add_child(subtitle)


func _build_menu() -> void:
	var menu := VBoxContainer.new()
	menu.name = "Menu"
	menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu.offset_left = -200.0
	menu.offset_top = -200.0
	menu.offset_right = 200.0
	menu.offset_bottom = 200.0
	menu.visible = false
	add_child(menu)

	var start_btn := Button.new()
	start_btn.text = "START MATCH"
	start_btn.custom_minimum_size = Vector2(300, 60)
	start_btn.add_theme_font_size_override("font_size", 28)
	start_btn.pressed.connect(_on_start)
	menu.add_child(start_btn)

	var track_btn := Button.new()
	track_btn.text = "SELECT TRACK"
	track_btn.custom_minimum_size = Vector2(300, 60)
	track_btn.add_theme_font_size_override("font_size", 28)
	track_btn.pressed.connect(_on_track_select)
	menu.add_child(track_btn)

	var settings_btn := Button.new()
	settings_btn.text = "SETTINGS"
	settings_btn.custom_minimum_size = Vector2(300, 60)
	settings_btn.add_theme_font_size_override("font_size", 28)
	settings_btn.pressed.connect(_on_settings)
	menu.add_child(settings_btn)

	var quit_btn := Button.new()
	quit_btn.text = "QUIT"
	quit_btn.custom_minimum_size = Vector2(300, 60)
	quit_btn.add_theme_font_size_override("font_size", 28)
	quit_btn.pressed.connect(_on_quit)
	menu.add_child(quit_btn)


func _process(delta: float) -> void:
	if in_menu:
		splash_timer += delta
		# Auto-start after 1 second only under the screenshot tool
		if splash_timer > SHOT_THRESHOLD and _is_shot_tool():
			_on_start()
			return
		# Show splash for 2 seconds, then fade out to menu
		if splash_timer > SPLASH_SECONDS and not splash_fading:
			splash_fading = true
			_fade_out_splash()


func _is_shot_tool() -> bool:
	var cs := get_tree().current_scene
	return cs != null and cs.name == "Shot"


func _show_menu() -> void:
	var splash := get_node_or_null("Splash")
	if splash:
		splash.visible = false
	var menu := get_node_or_null("Menu")
	if menu:
		menu.visible = true


func _fade_out_splash() -> void:
	var splash := get_node_or_null("Splash")
	if splash == null:
		_show_menu()
		return
	var tween := create_tween()
	tween.tween_property(splash, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(_show_menu)


func _on_start() -> void:
	in_menu = false
	visible = false
	# Set default track if none selected (Downtown Stadium for concept-arena match)
	if selected_track == null:
		var ts := TrackSystem.new()
		selected_track = ts.get_track("Downtown Stadium")
	start_game.emit()


func _input(event: InputEvent) -> void:
	# Auto-start for screenshot tool
	if event.is_action_pressed("ui_accept") and in_menu:
		_on_start()


func _on_settings() -> void:
	var settings_menu = load("res://src/view/settings_menu.gd").new()
	settings_menu.name = "SettingsMenu"
	add_child(settings_menu)
	visible = false
	settings_menu.settings_changed.connect(_on_settings_changed)


func _on_settings_changed() -> void:
	# Save settings when changed
	pass


func _on_track_select() -> void:
	var track_menu = load("res://src/view/track_menu.gd").new()
	track_menu.name = "TrackMenu"
	add_child(track_menu)
	visible = false
	track_menu.track_selected.connect(_on_track_selected)
	track_menu_ref = track_menu


func _on_track_selected(track_name: String) -> void:
	selected_track = track_menu_ref.get_track(track_name)
	visible = true


func _on_quit() -> void:
	quit_game.emit()
	get_tree().quit()