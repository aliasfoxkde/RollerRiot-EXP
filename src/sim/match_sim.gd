class_name MatchSim
extends RefCounted

var skaters: Array = []
var ball: BallState
var state: MatchState
var rng := RandomNumberGenerator.new()
var ai_enabled := true
var events: Array = []
var tick := 0


func _init(seed_value := 1) -> void:
	rng.seed = seed_value
	for i in 10:
		skaters.append(SkaterState.new(i))
	ball = BallState.new()
	state = MatchState.new()
	reset_positions()


static func spawn_position(id: int) -> Vector2:
	var x := float(id % 5 - 2) * 4.0
	var side := -1.0 if id < 5 else 1.0
	var row := 6.0 if id % 5 == 0 else 10.0
	return Vector2(x, side * row)


func reset_positions() -> void:
	for s: SkaterState in skaters:
		s.pos = spawn_position(s.id) + Vector2(rng.randf_range(-0.4, 0.4), rng.randf_range(-0.4, 0.4))
		s.vel = Vector2.ZERO
		s.facing = Vector2(0, 1) if s.team == 0 else Vector2(0, -1)
		s.boost = SimConfig.BOOST_MAX
		s.boosting = false
		s.push_cd = 0.0
		s.evade_cd = 0.0
		s.evade_time = 0.0
		s.stun_time = 0.0
		s.guard_time = 0.0
	ball = BallState.new()
	state.hold = 0.0
	state.hold_id = -1


func step(commands: Dictionary = {}) -> void:
	events.clear()
	tick += 1
	var dt := SimConfig.DT

	if state.phase == MatchState.Phase.FINISHED:
		return

	if state.phase == MatchState.Phase.KICKOFF:
		state.phase_time -= dt
		if state.phase_time <= 0:
			state.phase = MatchState.Phase.PLAY
			events.append({"type": "play"})
		return

	if state.phase == MatchState.Phase.GOAL:
		state.phase_time -= dt
		if state.phase_time <= 0:
			reset_positions()
			state.phase = MatchState.Phase.KICKOFF
			state.phase_time = SimConfig.KICKOFF_SECONDS
		return

	var cmds := TeamAI.commands(self) if ai_enabled else {}
	cmds.merge(commands, true)

	for s: SkaterState in skaters:
		var cmd: PlayerCommand = cmds.get(s.id, PlayerCommand.new())
		Movement.step(s, cmd, dt)

	Collision.separate(skaters)
	for s: SkaterState in skaters:
		Arena.confine(s)