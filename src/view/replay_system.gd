extends Node
## Replay system for Roller Riot
## Records match events and allows replay of key moments

class_name ReplaySystem

var recording := false
var replay_buffer: Array[ReplayFrame] = []
var max_buffer_size := 600  # 10 seconds at 60fps
var replay_mode := false
var replay_index := 0
var replay_speed := 1.0

signal replay_triggered(type: String)
signal replay_finished()


func _init() -> void:
	pass


func start_recording() -> void:
	recording = true
	replay_buffer.clear()


func stop_recording() -> void:
	recording = false


func record_frame(sim: MatchSim, delta: float) -> void:
	if not recording:
		return
	
	var frame := ReplayFrame.new()
	frame.tick = sim.tick
	frame.ball_pos = sim.ball.pos
	frame.ball_mode = sim.ball.mode
	frame.score = [sim.state.score[0], sim.state.score[1]]
	frame.phase = sim.state.phase
	
	# Record skater positions
	for skater in sim.skaters:
		var skater_data := {
			"id": skater.id,
			"pos": skater.pos,
			"vel": skater.vel,
			"team": skater.team,
			"role": skater.role,
			"stunned": skater.stun_time > 0,
			"boosting": skater.boosting
		}
		frame.skaters.append(skater_data)
	
	replay_buffer.append(frame)
	
	# Trim buffer if too large
	if replay_buffer.size() > max_buffer_size:
		replay_buffer.pop_front()


func trigger_replay(type: String) -> void:
	if replay_buffer.size() < 60:  # Need at least 1 second of footage
		return
	
	replay_mode = true
	replay_index = 0
	replay_speed = 0.5  # Slow motion for replays
	replay_triggered.emit(type)
	print("Replay triggered: ", type, " frames: ", replay_buffer.size())


func update_replay(delta: float) -> void:
	if not replay_mode:
		return
	
	replay_index += int(replay_speed)
	
	if replay_index >= replay_buffer.size():
		replay_mode = false
		replay_finished.emit()


func get_current_frame() -> ReplayFrame:
	if not replay_mode or replay_index >= replay_buffer.size():
		return null
	return replay_buffer[replay_index]


func get_replay_frames() -> Array[ReplayFrame]:
	return replay_buffer


class ReplayFrame:
	var tick: int
	var ball_pos: Vector2
	var ball_mode: int
	var score: Array[int]
	var phase: int
	var skaters: Array[Dictionary] = []