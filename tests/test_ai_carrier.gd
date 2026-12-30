extends "res://tests/sim_case.gd"


func _play(seed_value: int) -> MatchSim:
	var sim := MatchSim.new(seed_value)
	sim.state.phase = MatchState.Phase.PLAY
	return sim


func test_ai_does_not_pass_instantly() -> void:
	var sim := _play(1)
	Ball.give(sim.ball, sim.skaters[0])
	sim.skaters[5].pos = sim.skaters[0].pos + Vector2(0, 2)
	var cmds: Dictionary = TeamAI.commands(sim)
	check(not cmds[0].do_pass, "must hold at least AI_MIN_CARRY")


func test_free_carrier_heads_for_the_zone() -> void:
	var sim := quiet_sim()
	sim.ai_enabled = true
	sim.skaters[0].pos = Vector2(0, 0)
	Ball.give(sim.ball, sim.skaters[0])
	var cmds: Dictionary = TeamAI.commands(sim)
	check(cmds[0].move.y > 0.7, "team 0 carrier drives toward +y, got %s" % cmds[0].move)
