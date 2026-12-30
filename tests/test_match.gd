extends "res://tests/sim_case.gd"


func _score(sim: MatchSim, id: int) -> void:
	var team: int = sim.skaters[id].team
	sim.state.phase = MatchState.Phase.PLAY
	sim.skaters[id].pos = Arena.zone_center(team)
	sim.skaters[id].stun_time = 0.0
	Ball.give(sim.ball, sim.skaters[id])
	run_ticks(sim, 185)


func test_goal_pause_then_fresh_kickoff() -> void:
	var sim := quiet_sim()
	_score(sim, 0)
	check_eq(sim.state.phase, MatchState.Phase.GOAL, "goal pause")
	run_ticks(sim, 122)
	check_eq(sim.state.phase, MatchState.Phase.KICKOFF, "kickoff")
	check_eq(sim.ball.mode, BallState.Mode.FREE, "ball reset")
	check_eq(sim.ball.pos, Vector2.ZERO, "at centre")
	check(sim.skaters[0].pos.distance_to(MatchSim.spawn_position(0)) < 0.7, "respawned")


func test_clock_runs_only_in_play() -> void:
	var sim := MatchSim.new(1)
	sim.ai_enabled = false
	run_ticks(sim, 120)
	check_eq(sim.state.clock, 180.0, "frozen during kickoff")


func test_target_score_finishes() -> void:
	var sim := quiet_sim()
	sim.state.score[0] = 4
	_score(sim, 0)
	check_eq(sim.state.phase, MatchState.Phase.FINISHED, "first to five")


func test_tie_goes_to_overtime_and_one_goal_wins() -> void:
	var sim := quiet_sim()
	sim.state.clock = 0.01
	run_ticks(sim, 2)
	check(sim.state.overtime, "overtime")
	_score(sim, 5)
	check_eq(sim.state.phase, MatchState.Phase.FINISHED, "golden goal")
	check_eq(sim.state.score[1], 1, "team 1 won")


func test_lead_at_time_wins_without_overtime() -> void:
	var sim := quiet_sim()
	sim.state.score[1] = 1
	sim.state.clock = 0.01
	run_ticks(sim, 2)
	check_eq(sim.state.phase, MatchState.Phase.FINISHED, "finished")
	check(not sim.state.overtime, "no overtime")


func test_overtime_cannot_last_forever() -> void:
	var sim := quiet_sim()
	sim.state.overtime = true
	sim.state.clock = 0.01
	run_ticks(sim, 2)
	check_eq(sim.state.phase, MatchState.Phase.FINISHED, "draw")
