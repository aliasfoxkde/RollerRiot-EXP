extends "res://tests/sim_case.gd"


func _play(seed_value: int) -> MatchSim:
	var sim := MatchSim.new(seed_value)
	sim.state.phase = MatchState.Phase.PLAY
	return sim


func test_every_skater_gets_a_command_and_sim_is_not_mutated() -> void:
	var sim := _play(1)
	var before: Vector2 = sim.skaters[3].pos
	var cmds: Dictionary = TeamAI.commands(sim)
	check_eq(cmds.size(), 10, "ten commands")
	check_eq(sim.skaters[3].pos, before, "read only")


func test_one_chaser_per_team_not_a_swarm() -> void:
	var sim := _play(1)
	run_ticks(sim, 45)
	for team in 2:
		var near := 0
		for s in sim.skaters:
			if s.team == team and s.pos.distance_to(sim.ball.pos) < 3.0:
				near += 1
		check(near <= 2, "team %d has %d skaters on the ball" % [team, near])


func test_somebody_gets_the_ball_quickly() -> void:
	var sim := _play(2)
	var got := false
	for i in 180:
		sim.step()
		got = got or sim.ball.mode == BallState.Mode.CARRIED
	check(got, "nobody picked up the ball in 3 s")
