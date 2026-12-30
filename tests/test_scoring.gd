extends "res://tests/sim_case.gd"


func _carrier_in_zone() -> MatchSim:
	var sim := quiet_sim()
	sim.skaters[0].pos = Arena.zone_center(0)
	Ball.give(sim.ball, sim.skaters[0])
	return sim


func test_full_hold_scores_exactly_once() -> void:
	var sim := _carrier_in_zone()
	run_ticks(sim, 148)
	check_eq(sim.state.score[0], 0, "not yet")
	run_ticks(sim, 4)
	check_eq(sim.state.score[0], 1, "scored")
	run_ticks(sim, 60)
	check_eq(sim.state.score[0], 1, "only once")


func test_leaving_the_zone_resets_the_hold() -> void:
	var sim := _carrier_in_zone()
	run_ticks(sim, 120)
	sim.skaters[0].pos = Vector2(0, 0)
	run_ticks(sim, 1)
	check_eq(sim.state.hold, 0.0, "reset")


func test_new_carrier_restarts_the_hold() -> void:
	var sim := _carrier_in_zone()
	run_ticks(sim, 120)
	sim.skaters[1].pos = Arena.zone_center(0) + Vector2(2, 0)
	Ball.give(sim.ball, sim.skaters[1])
	run_ticks(sim, 1)
	check(sim.state.hold < 0.1, "restarted")
