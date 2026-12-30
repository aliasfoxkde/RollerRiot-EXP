extends "res://tests/test_case.gd"
## The gate that attempt #1 never had: real AI matches must actually be games.


func test_six_ai_matches() -> void:
	var goals := 0
	var scoreless := 0
	var passes := 0
	var spread := 0.0
	var samples := 0
	var play_seconds := 0.0
	var wins := [0, 0]
	for seed_value in range(1, 7):
		var sim := MatchSim.new(seed_value)
		var ticks := 0
		while sim.state.phase != MatchState.Phase.FINISHED and ticks < 30000:
			sim.step()
			ticks += 1
			if sim.state.phase != MatchState.Phase.PLAY:
				continue
			play_seconds += SimConfig.DT
			for e in sim.events:
				if e.type == "pass":
					passes += 1
			if ticks % 60 == 0:
				for team in 2:
					var mates: Array = sim.skaters.filter(func(s): return s.team == team)
					var centre := Vector2.ZERO
					for s in mates:
						centre += s.pos / 5.0
					for s in mates:
						spread += s.pos.distance_to(centre) / 5.0
					samples += 1
		check(ticks < 30000, "seed %d never finished" % seed_value)
		for s in sim.skaters:
			check(s.pos.is_finite() and Arena.clamp_point(s.pos, 0.5).is_equal_approx(s.pos), "skater left the arena")
		var total: int = sim.state.score[0] + sim.state.score[1]
		goals += total
		if total == 0:
			scoreless += 1
		if sim.state.score[0] != sim.state.score[1]:
			wins[0 if sim.state.score[0] > sim.state.score[1] else 1] += 1
		print("  seed %d: %d-%d" % [seed_value, sim.state.score[0], sim.state.score[1]])
	print("  goals=%d scoreless=%d passes/min=%.1f spread=%.1f wins=%s" % [goals, scoreless, passes / play_seconds * 60.0, spread / samples, wins])
	check(goals >= 12, "too few goals: %d" % goals)
	check(scoreless <= 1, "too many 0-0 matches: %d" % scoreless)
	check(passes / play_seconds * 60.0 <= 30.0, "pass spam")
	check(spread / samples >= 5.0, "teammates are clumping")


func test_same_seed_same_match() -> void:
	var a := MatchSim.new(9)
	var b := MatchSim.new(9)
	for i in 3000:
		a.step()
		b.step()
	for i in 10:
		check_eq(a.skaters[i].pos, b.skaters[i].pos, "skater %d" % i)
	check_eq(a.ball.pos, b.ball.pos, "ball")
