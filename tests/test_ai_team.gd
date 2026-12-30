extends "res://tests/sim_case.gd"


func _their_ball() -> MatchSim:
	var sim := quiet_sim()
	sim.ai_enabled = true
	sim.skaters[5].pos = Vector2(0, 0)
	Ball.give(sim.ball, sim.skaters[5])
	sim.skaters[5].evade_time = 0.0
	return sim


func test_nearest_defender_chases_and_pushes() -> void:
	var sim := _their_ball()
	sim.skaters[2].pos = Vector2(0, -1.5)
	var cmds: Dictionary = TeamAI.commands(sim)
	check(cmds[2].move.y > 0.9, "drives at the carrier")
	check(cmds[2].do_push, "pushes when in range")
	var pushers := 0
	for i in 5:
		pushers += 1 if cmds[i].do_push else 0
	check_eq(pushers, 1, "only the chaser pushes")


func test_other_defenders_fall_back_toward_their_own_end() -> void:
	var sim := _their_ball()
	for i in 5:
		sim.skaters[i].pos = Vector2(-8.0 + i * 4.0, 3.0)
	sim.skaters[2].pos = Vector2(0, 1.5)
	var cmds: Dictionary = TeamAI.commands(sim)
	var back := 0
	for i in 5:
		back += 1 if cmds[i].move.y < -0.3 else 0
	check(back >= 3, "at least three retreat to cover, got %d" % back)


func test_supports_spread_to_different_places() -> void:
	var sim := quiet_sim()
	sim.ai_enabled = true
	for i in 5:
		sim.skaters[i].pos = Vector2(i * 0.1, -10.0)
	Ball.give(sim.ball, sim.skaters[0])
	run_ticks(sim, 90, {0: command()})
	var apart := 0
	for i in range(1, 5):
		for j in range(i + 1, 5):
			apart += 1 if sim.skaters[i].pos.distance_to(sim.skaters[j].pos) > 3.0 else 0
	check(apart >= 4, "supports separate, got %d pairs" % apart)
