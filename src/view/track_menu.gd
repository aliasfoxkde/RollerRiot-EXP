extends Control

signal track_selected(track_name: String)

var track_system: TrackSystem
var track_buttons: Array[Button] = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	track_system = TrackSystem.new()
	_build_track_list()


func _build_track_list() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(600, 500)
	vbox.add_theme_constant_override("separation", 20)
	add_child(vbox)

	var title := Label.new()
	title.text = "SELECT TRACK"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	vbox.add_child(title)

	for track in track_system.available_tracks:
		var panel := Panel.new()
		panel.custom_minimum_size = Vector2(600, 120)
		vbox.add_child(panel)

		var hbox := HBoxContainer.new()
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		hbox.add_theme_constant_override("separation", 20)
		panel.add_child(hbox)

		var info_vbox := VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(info_vbox)

		var name_label := Label.new()
		name_label.text = track.name
		name_label.add_theme_font_size_override("font_size", 28)
		info_vbox.add_child(name_label)

		var desc_label := Label.new()
		desc_label.text = track.description
		desc_label.add_theme_font_size_override("font_size", 18)
		desc_label.modulate = Color.GRAY
		info_vbox.add_child(desc_label)

		var difficulty_label := Label.new()
		difficulty_label.text = "Difficulty: " + "★".repeat(track.difficulty)
		difficulty_label.add_theme_font_size_override("font_size", 20)
		difficulty_label.modulate = track.accent_color
		info_vbox.add_child(difficulty_label)

		var select_btn := Button.new()
		select_btn.text = "SELECT"
		select_btn.custom_minimum_size = Vector2(120, 60)
		select_btn.add_theme_font_size_override("font_size", 20)
		select_btn.pressed.connect(_on_track_selected.bind(track.name))
		hbox.add_child(select_btn)

		track_buttons.append(select_btn)

	var back_btn := Button.new()
	back_btn.text = "BACK"
	back_btn.custom_minimum_size = Vector2(200, 60)
	back_btn.add_theme_font_size_override("font_size", 24)
	back_btn.pressed.connect(_on_back)
	vbox.add_child(back_btn)


func _on_track_selected(track_name: String) -> void:
	track_selected.emit(track_name)
	queue_free()


func _on_back() -> void:
	queue_free()


func get_track(track_name: String) -> TrackSystem.TrackDesign:
	return track_system.get_track(track_name)