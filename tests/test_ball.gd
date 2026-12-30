extends "res://tests/sim_case.gd"


func test_free_ball_goes_to_nearest_skater() -> void:
	var sim := quiet_sim()
	sim.skaters[2].pos = Vector2(1.1, 0)
	sim.skaters[7].pos = Vector2(-0.9, 0)
	check_eq(Ball.try_pickup(sim.ball, sim.skaters), 7, "nearest wins")
	check_eq(sim.ball.carrier, 7, "carrier")
	check_eq(sim.ball.mode, BallState.Mode.CARRIED, "mode")
	check(sim.skaters[7].evade_time > 0.5, "protected just after gaining the ball")


func test_no_pickup_out_of_range_or_stunned() -> void:
	var sim := quiet_sim()
	sim.skaters[0].pos = Vector2(2.0, 0)
	check_eq(Ball.try_pickup(sim.ball, sim.skaters), -1, "too far")
	sim.skaters[0].pos = Vector2(0.5, 0)
	sim.skaters[0].stun_time = 0.3
	check_eq(Ball.try_pickup(sim.ball, sim.skaters), -1, "stunned")


func test_carried_ball_follows_in_front() -> void:
	var sim := quiet_sim()
	sim.skaters[0].pos = Vector2(2, 3)
	Ball.give(sim.ball, sim.skaters[0])
	Ball.step(sim.ball, sim.skaters, SimConfig.DT)
	check(sim.ball.pos.is_equal_approx(Vector2(2, 3.7)), "0.7 m in front, got %s" % sim.ball.pos)
