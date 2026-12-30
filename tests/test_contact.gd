extends "res://tests/sim_case.gd"


func _setup() -> MatchSim:
	var sim := quiet_sim()
	sim.skaters[0].pos = Vector2(0, 0)
	sim.skaters[0].facing = Vector2(0, 1)
	sim.skaters[5].pos = Vector2(0, 1.5)
	Ball.give(sim.ball, sim.skaters[5])
	sim.skaters[5].evade_time = 0.0
	return sim


func test_first_hit_only_breaks_the_carriers_guard() -> void:
	var sim := _setup()
	check_eq(Contact.try_push(sim.skaters[0], sim.skaters, sim.ball), 5, "hit")
	check(sim.skaters[5].guard_time > 0.0, "guard broken")
	check_eq(sim.skaters[5].stun_time, 0.0, "not stunned")
	check_eq(sim.ball.carrier, 5, "keeps the ball")


func test_second_hit_stuns_and_knocks_the_ball_loose() -> void:
	var sim := _setup()
	sim.skaters[5].guard_time = 2.0
	check_eq(Contact.try_push(sim.skaters[0], sim.skaters, sim.ball), 5, "hit")
	check(sim.skaters[5].stun_time > 0.0, "stunned")
	check(sim.skaters[5].vel.y > 5.0, "knocked away")
	check_eq(sim.ball.mode, BallState.Mode.FREE, "ball loose")
	check_eq(sim.ball.locked_id, 5, "victim cannot grab it straight back")


func test_cooldown_applies_even_on_a_miss() -> void:
	var sim := _setup()
	sim.skaters[0].facing = Vector2(0, -1)
	check_eq(Contact.try_push(sim.skaters[0], sim.skaters, sim.ball), -1, "behind: miss")
	sim.skaters[0].facing = Vector2(0, 1)
	check_eq(Contact.try_push(sim.skaters[0], sim.skaters, sim.ball), -1, "still cooling down")


func test_evade_beats_push() -> void:
	var sim := _setup()
	check(Contact.try_evade(sim.skaters[5]), "evade starts")
	check(not Contact.try_evade(sim.skaters[5]), "has a cooldown")
	check_eq(Contact.try_push(sim.skaters[0], sim.skaters, sim.ball), -1, "cannot be hit")
	check_eq(sim.ball.carrier, 5, "keeps the ball")


func test_teammates_cannot_be_pushed() -> void:
	var sim := _setup()
	sim.skaters[5].pos = Vector2(10, 10)
	sim.skaters[1].pos = Vector2(0, 1.5)
	check_eq(Contact.try_push(sim.skaters[0], sim.skaters, sim.ball), -1, "no friendly fire")


func test_non_carrier_is_stunned_by_one_hit() -> void:
	var sim := _setup()
	sim.ball.mode = BallState.Mode.FREE
	sim.ball.carrier = -1
	Contact.try_push(sim.skaters[0], sim.skaters, sim.ball)
	check(sim.skaters[5].stun_time > 0.0, "stunned")
