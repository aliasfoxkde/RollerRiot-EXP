extends Node

var master_volume: float = 1.0
var effects_volume: float = 1.0
var reduce_motion: bool = false
var match_length: int = 180

const SETTINGS_PATH := "user://settings.cfg"


func _ready() -> void:
	load_settings()


func load_settings() -> void:
	var config := ConfigFile.new()
	var err := config.load(SETTINGS_PATH)
	if err != OK:
		return
	master_volume = config.get_value("audio", "master_volume", 1.0)
	effects_volume = config.get_value("audio", "effects_volume", 1.0)
	reduce_motion = config.get_value("video", "reduce_motion", false)
	match_length = config.get_value("match", "match_length", 180)


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "effects_volume", effects_volume)
	config.set_value("video", "reduce_motion", reduce_motion)
	config.set_value("match", "match_length", match_length)
	config.save(SETTINGS_PATH)


func get_match_length() -> int:
	return match_length