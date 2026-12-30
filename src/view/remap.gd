extends Control

var settings_path := "user://settings.cfg"
var actions: Array[String] = []
var listening_action := ""


func _ready() -> void:
	visible = false
	actions = [
		"move_forward", "move_back", "move_left", "move_right",
		"boost", "brake", "push", "pass", "evade", "switch_player",
		"pause", "restart"
	]
	_build_ui()


func _build_ui() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(400, 500)
	add_child(panel)

	var vbox := VBoxContainer.new()
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Key Bindings"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	for action in actions:
		var hbox := HBoxContainer.new()
		vbox.add_child(hbox)

		var label := Label.new()
		label.text = action.replace("_", " ").capitalize()
		label.custom_minimum_size = Vector2(200, 0)
		hbox.add_child(label)

		var button := Button.new()
		button.text = _get_key_text(action)
		button.custom_minimum_size = Vector2(150, 0)
		button.pressed.connect(_on_button_pressed.bind(action, button))
		hbox.add_child(button)

	var reset_button := Button.new()
	reset_button.text = "Reset to Defaults"
	reset_button.pressed.connect(_reset_to_defaults)
	vbox.add_child(reset_button)

	var close_button := Button.new()
	close_button.text = "Close"
	close_button.pressed.connect(_close)
	vbox.add_child(close_button)


func _get_key_text(action: String) -> String:
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return "None"
	var event: InputEvent = events[0]
	if event is InputEventKey:
		return OS.get_keycode_string(event.keycode)
	elif event is InputEventJoypadButton:
		return "Button " + str(event.button_index)
	return "Unknown"


func _on_button_pressed(action: String, button: Button) -> void:
	listening_action = action
	button.text = "Press a key..."


func _input(event: InputEvent) -> void:
	if listening_action == "":
		return
	if event is InputEventKey and event.pressed:
		InputMap.action_erase_events(listening_action)
		InputMap.action_add_event(listening_action, event)
		_save_bindings()
		var button := _find_button(listening_action)
		if button:
			button.text = _get_key_text(listening_action)
		listening_action = ""
	elif event is InputEventJoypadButton and event.pressed:
		InputMap.action_erase_events(listening_action)
		InputMap.action_add_event(listening_action, event)
		_save_bindings()
		var button := _find_button(listening_action)
		if button:
			button.text = _get_key_text(listening_action)
		listening_action = ""


func _find_button(action: String) -> Button:
	for child in get_children():
		if child is PanelContainer:
			var vbox: VBoxContainer = child.get_child(0)
			for hbox in vbox.get_children():
				if hbox is HBoxContainer:
					var label: Label = hbox.get_child(0)
					if label.text.replace(" ", "_").to_lower() == action:
						return hbox.get_child(1)
	return null


func _save_bindings() -> void:
	var config := ConfigFile.new()
	config.load(settings_path)
	for action in actions:
		var events := InputMap.action_get_events(action)
		if not events.is_empty():
			config.set_value("bindings", action, events[0])
	config.save(settings_path)


func _load_bindings() -> void:
	var config := ConfigFile.new()
	var err := config.load(settings_path)
	if err != OK:
		return
	for action in actions:
		var event: InputEvent = config.get_value("bindings", action, null)
		if event:
			InputMap.action_erase_events(action)
			InputMap.action_add_event(action, event)


func _reset_to_defaults() -> void:
	# Reload default bindings from project.godot
	# This is a simplified version; in practice you'd store defaults
	pass


func _close() -> void:
	visible = false