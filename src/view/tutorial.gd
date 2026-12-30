extends Control

var hints_shown: Dictionary = {}
var settings_path := "user://settings.cfg"
var current_hint: Label


func _ready() -> void:
	visible = false
	_build_ui()
	_load_hints_shown()


func _build_ui() -> void:
	current_hint = Label.new()
	current_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	current_hint.position.y = -100
	current_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	current_hint.add_theme_font_size_override("font_size", 24)
	add_child(current_hint)

	var skip_button := Button.new()
	skip_button.text = "Skip"
	skip_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	skip_button.position.y = -50
	skip_button.pressed.connect(_skip)
	add_child(skip_button)


func show_hint(hint_id: String, text: String) -> void:
	if hint_id in hints_shown:
		return
	hints_shown[hint_id] = true
	current_hint.text = text
	visible = true
	_save_hints_shown()


func _skip() -> void:
	visible = false


func _save_hints_shown() -> void:
	var config := ConfigFile.new()
	config.load(settings_path)
	for hint_id in hints_shown:
		config.set_value("tutorial", hint_id, true)
	config.save(settings_path)


func _load_hints_shown() -> void:
	var config := ConfigFile.new()
	var err := config.load(settings_path)
	if err != OK:
		return
	for hint_id in ["move", "boost", "pass", "push", "evade", "hold_zone"]:
		hints_shown[hint_id] = config.get_value("tutorial", hint_id, false)


func update(sim: MatchSim, human_id: int) -> void:
	var human: SkaterState = sim.skaters[human_id]

	if human.vel.length() > 2.0 and not "move" in hints_shown:
		show_hint("move", "Use WASD to move")

	if human.boosting and not "boost" in hints_shown:
		show_hint("boost", "Hold Shift to boost")

	if human.push_cd > 0.3 and not "push" in hints_shown:
		show_hint("push", "Press Q to push")

	if human.evade_time > 0 and not "evade" in hints_shown:
		show_hint("evade", "Press Space to evade")

	if human.holding and not "hold_zone" in hints_shown:
		show_hint("hold_zone", "Hold the zone to score")