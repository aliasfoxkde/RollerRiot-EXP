extends "res://tests/cmd_case.gd"


## A sim in open play, AI off, everyone parked out of the way along the side walls.
func quiet_sim() -> MatchSim:
	var sim := MatchSim.new(1)
	sim.ai_enabled = false
	sim.state.phase = MatchState.Phase.PLAY
	for i in 10:
		sim.skaters[i].pos = Vector2(-13.0 if i < 5 else 13.0, -12.0 + (i % 5) * 6.0)
	sim.ball.pos = Vector2(0, 0)
	return sim


func run_ticks(sim: MatchSim, ticks: int, commands: Dictionary = {}) -> void:
	for i in ticks:
		sim.step(commands)
