extends "res://tests/sim_case.gd"


func _setup() -> MatchSim:
	var sim := quiet_sim()
	sim.skaters[0].pos = Vector2(0, 0)
	sim.skaters[1].pos = Vector2(0, 10)
	sim.skaters[2].pos = Vector2(8, 0)
	Ball.give(sim.ball, sim.skaters[0])
	return sim


func test_target_follows_aim() -> void:
	var sim := _setup()
	check_eq(Ball.pick_target(sim.skaters[0], sim.skaters, Vector2(0, 1)), 1, "aim up")
	check_eq(Ball.pick_target(sim.skaters[0], sim.skaters, Vector2(1, 0)), 2, "aim right")
	check_eq(Ball.pick_target(sim.skaters[0], sim.skaters, Vector2(0, -1)), 2, "nothing in cone: nearest teammate")


func test_pass_arrives() -> void:
	var sim := _setup()
	check(Ball.throw_to(sim.ball, sim.skaters[0], 1), "throw accepted")
	check_eq(sim.ball.mode, BallState.Mode.FLIGHT, "in flight")
	for i in 60:
		Ball.step(sim.ball, sim.skaters, SimConfig.DT)
		if sim.ball.mode != BallState.Mode.FLIGHT:
			break
	check_eq(sim.ball.carrier, 1, "receiver has it")


func test_opponent_in_the_lane_intercepts() -> void:
	var sim := _setup()
	sim.skaters[5].pos = Vector2(0, 5)
	Ball.throw_to(sim.ball, sim.skaters[0], 1)
	for i in 60:
		Ball.step(sim.ball, sim.skaters, SimConfig.DT)
		if sim.ball.mode != BallState.Mode.FLIGHT:
			break
	check_eq(sim.ball.carrier, 5, "intercepted")


func test_invalid_throws_are_rejected() -> void:
	var sim := _setup()
	check(not Ball.throw_to(sim.ball, sim.skaters[1], 2), "not the carrier")
	check(not Ball.throw_to(sim.ball, sim.skaters[0], 0), "to self")
	check(not Ball.throw_to(sim.ball, sim.skaters[0], -1), "no target")
	check_eq(sim.ball.carrier, 0, "still carried")


func test_pass_command_through_the_sim() -> void:
	var sim := _setup()
	var c := command(Vector2(0, 1))
	c.do_pass = true
	sim.step({0: c})
	check_eq(sim.ball.mode, BallState.Mode.FLIGHT, "sim threw it")
	run_ticks(sim, 60)
	check_eq(sim.ball.carrier, 1, "and it arrived")
