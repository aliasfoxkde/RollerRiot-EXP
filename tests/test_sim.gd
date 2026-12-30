extends "res://tests/sim_case.gd"


func test_spawns_are_legal_and_apart() -> void:
	var sim := MatchSim.new(3)
	check_eq(sim.skaters.size(), 10, "ten skaters")
	for a in sim.skaters:
		check(signf(a.pos.y) == (-1.0 if a.team == 0 else 1.0), "own half")
		for b in sim.skaters:
			if a.id < b.id:
				check(a.pos.distance_to(b.pos) > 1.5, "spawn overlap %d %d" % [a.id, b.id])


func test_kickoff_freezes_then_play_starts() -> void:
	var sim := MatchSim.new(3)
	sim.ai_enabled = false
	var start: Vector2 = sim.skaters[0].pos
	run_ticks(sim, 60, {0: command(Vector2(0, 1))})
	check_eq(sim.skaters[0].pos, start, "frozen during kickoff")
	run_ticks(sim, 180, {0: command(Vector2(0, 1))})
	check_eq(sim.state.phase, MatchState.Phase.PLAY, "playing after 3 s")
	check(sim.skaters[0].pos.y > start.y + 1.0, "moves once playing")


func test_commands_only_move_their_own_skater() -> void:
	var sim := quiet_sim()
	var other: Vector2 = sim.skaters[1].pos
	run_ticks(sim, 30, {0: command(Vector2(1, 0))})
	check(sim.skaters[0].pos.x > -13.0, "commanded skater moved")
	check_eq(sim.skaters[1].pos, other, "others did not")
