extends Node

var push_player: AudioStreamPlayer
var pickup_player: AudioStreamPlayer
var pass_player: AudioStreamPlayer
var goal_player: AudioStreamPlayer
var whistle_player: AudioStreamPlayer
var crowd_player: AudioStreamPlayer


func _ready() -> void:
	push_player = AudioStreamPlayer.new()
	push_player.stream = _generate_impact()
	add_child(push_player)

	pickup_player = AudioStreamPlayer.new()
	pickup_player.stream = _generate_pickup()
	add_child(pickup_player)

	pass_player = AudioStreamPlayer.new()
	pass_player.stream = _generate_pass()
	add_child(pass_player)

	goal_player = AudioStreamPlayer.new()
	goal_player.stream = _generate_goal()
	add_child(goal_player)

	whistle_player = AudioStreamPlayer.new()
	whistle_player.stream = _generate_whistle()
	add_child(whistle_player)

	crowd_player = AudioStreamPlayer.new()
	crowd_player.stream = _generate_crowd()
	crowd_player.volume_db = -10.0
	add_child(crowd_player)


func update(sim: MatchSim) -> void:
	for event in sim.events:
		match event.type:
			"push":
				push_player.play()
			"pickup":
				pickup_player.play()
			"pass":
				pass_player.play()
			"goal":
				goal_player.play()
			"play":
				whistle_player.play()
			"overtime":
				whistle_player.play()


func _generate_impact() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.1
	var samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		var t := float(i) / sample_rate
		var envelope := exp(-t * 20.0)
		var sample := sin(t * 200.0 * TAU) * envelope * 0.3
		var int_sample := int(clampf(sample, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, int_sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav


func _generate_pickup() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.15
	var samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		var t := float(i) / sample_rate
		var envelope := exp(-t * 15.0)
		var sample := sin(t * 400.0 * TAU) * envelope * 0.25
		var int_sample := int(clampf(sample, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, int_sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav


func _generate_pass() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.2
	var samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		var t := float(i) / sample_rate
		var envelope := exp(-t * 10.0)
		var sample := sin(t * 300.0 * TAU + sin(t * 50.0) * 2.0) * envelope * 0.2
		var int_sample := int(clampf(sample, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, int_sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav


func _generate_goal() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.5
	var samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		var t := float(i) / sample_rate
		var envelope := exp(-t * 5.0)
		var sample := (sin(t * 150.0 * TAU) + sin(t * 200.0 * TAU) * 0.5) * envelope * 0.3
		var int_sample := int(clampf(sample, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, int_sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav


func _generate_whistle() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.3
	var samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		var t := float(i) / sample_rate
		var envelope := exp(-t * 8.0)
		var sample := sin(t * 800.0 * TAU) * envelope * 0.2
		var int_sample := int(clampf(sample, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, int_sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav


func _generate_crowd() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 2.0
	var samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		var t := float(i) / sample_rate
		var sample := (sin(t * 60.0 * TAU) + sin(t * 80.0 * TAU) * 0.7 + sin(t * 100.0 * TAU) * 0.5) * 0.1
		var int_sample := int(clampf(sample, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, int_sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav