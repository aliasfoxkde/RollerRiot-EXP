extends Control

signal settings_changed

var audio_panel: Panel
var video_panel: Panel
var controls_panel: Panel

var master_slider: HSlider
var music_slider: HSlider
var sfx_slider: HSlider

var fullscreen_check: CheckBox
var vsync_check: CheckBox
var reduce_motion_check: CheckBox


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_audio_panel()
	_build_video_panel()
	_build_controls_panel()


func _build_audio_panel() -> void:
	audio_panel = Panel.new()
	audio_panel.name = "AudioPanel"
	audio_panel.position = Vector2(100, 100)
	audio_panel.size = Vector2(400, 300)
	add_child(audio_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 20)
	audio_panel.add_child(vbox)

	var title := Label.new()
	title.text = "AUDIO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	vbox.add_child(title)

	# Master volume
	var master_label := Label.new()
	master_label.text = "Master Volume"
	vbox.add_child(master_label)
	master_slider = HSlider.new()
	master_slider.min_value = 0.0
	master_slider.max_value = 1.0
	master_slider.step = 0.05
	master_slider.value = AudioServer.get_bus_volume_db(0) / 20.0 + 1.0
	master_slider.value_changed.connect(_on_master_volume_changed)
	vbox.add_child(master_slider)

	# Music volume
	var music_label := Label.new()
	music_label.text = "Music Volume"
	vbox.add_child(music_label)
	music_slider = HSlider.new()
	music_slider.min_value = 0.0
	music_slider.max_value = 1.0
	music_slider.step = 0.05
	music_slider.value = 0.7
	vbox.add_child(music_slider)

	# SFX volume
	var sfx_label := Label.new()
	sfx_label.text = "Effects Volume"
	vbox.add_child(sfx_label)
	sfx_slider = HSlider.new()
	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.05
	sfx_slider.value = 0.8
	vbox.add_child(sfx_slider)


func _build_video_panel() -> void:
	video_panel = Panel.new()
	video_panel.name = "VideoPanel"
	video_panel.position = Vector2(550, 100)
	video_panel.size = Vector2(400, 300)
	add_child(video_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 20)
	video_panel.add_child(vbox)

	var title := Label.new()
	title.text = "VIDEO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	vbox.add_child(title)

	# Fullscreen
	fullscreen_check = CheckBox.new()
	fullscreen_check.text = "Fullscreen"
	fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	vbox.add_child(fullscreen_check)

	# VSync
	vsync_check = CheckBox.new()
	vsync_check.text = "VSync"
	vsync_check.button_pressed = true
	vsync_check.toggled.connect(_on_vsync_toggled)
	vbox.add_child(vsync_check)

	# Reduce motion
	reduce_motion_check = CheckBox.new()
	reduce_motion_check.text = "Reduce Motion"
	reduce_motion_check.button_pressed = false
	vbox.add_child(reduce_motion_check)


func _build_controls_panel() -> void:
	controls_panel = Panel.new()
	controls_panel.name = "ControlsPanel"
	controls_panel.position = Vector2(1000, 100)
	controls_panel.size = Vector2(400, 300)
	add_child(controls_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 10)
	controls_panel.add_child(vbox)

	var title := Label.new()
	title.text = "CONTROLS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	vbox.add_child(title)

	var controls_text := Label.new()
	controls_text.text = """WASD - Move
Shift - Boost
C - Brake
Q - Push
E - Pass
Space - Evade
Tab - Switch Player
Esc - Pause
R - Restart
F3 - Debug"""
	controls_text.add_theme_font_size_override("font_size", 18)
	vbox.add_child(controls_text)


func _on_master_volume_changed(value: float) -> void:
	var db := linear_to_db(value)
	AudioServer.set_bus_volume_db(0, db)
	settings_changed.emit()


func _on_fullscreen_toggled(pressed: bool) -> void:
	if pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	settings_changed.emit()


func _on_vsync_toggled(pressed: bool) -> void:
	if pressed:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	settings_changed.emit()