class_name TeamAI


static func commands(sim: MatchSim) -> Dictionary:
	var out: Dictionary = {}
	for s: SkaterState in sim.skaters:
		out[s.id] = PlayerCommand.new()
	var ball := sim.ball
	var holder := ball.carrier if ball.mode != BallState.Mode.FLIGHT else -1
	for team in 2:
		var attack := 1.0 if team == 0 else -1.0
		var goal := Arena.zone_center(team)
		var own := Arena.zone_center(1 - team)
		var mates: Array = sim.skaters.filter(func(s): return s.team == team)
		var foes: Array = sim.skaters.filter(func(s): return s.team != team)
		if holder == -1:
			_loose_ball(sim, out, team, attack, goal, own, mates, foes, ball)
		elif sim.skaters[holder].team == team:
			_own_possession(sim, out, team, attack, goal, own, mates, foes, ball, holder)
		else:
			_their_possession(sim, out, team, attack, goal, own, mates, foes, ball, holder)
	return out


static func _go(s: SkaterState, target: Vector2, cmd: PlayerCommand, ram := false) -> void:
	var to := Arena.clamp_point(target, SimConfig.SKATER_RADIUS) - s.pos
	if ram:
		cmd.move = to.normalized()
	elif to.length() < 1.0:
		cmd.brake = s.vel.length() > 2.0
	else:
		cmd.move = to.normalized() * minf(1.0, to.length() / 4.0)


static func _nearest(p: Vector2, list: Array) -> SkaterState:
	var best: SkaterState = null
	var best_dist := INF
	for s: SkaterState in list:
		var d := s.pos.distance_to(p)
		if d < best_dist:
			best_dist = d
			best = s
	return best


static func _by_distance(list: Array, p: Vector2) -> Array:
	var sorted := list.duplicate()
	sorted.sort_custom(func(a, b):
		var da: float = a.pos.distance_to(p) + (100.0 if a.stun_time > 0 else 0.0) + a.id * 0.0001
		var db: float = b.pos.distance_to(p) + (100.0 if b.stun_time > 0 else 0.0) + b.id * 0.0001
		return da < db)
	return sorted


static func _loose_ball(sim: MatchSim, out: Dictionary, team: int, attack: float, goal: Vector2, own: Vector2, mates: Array, foes: Array, ball: BallState) -> void:
	var aim := ball.pos + ball.vel * 0.25
	if ball.mode == BallState.Mode.FLIGHT:
		aim = sim.skaters[ball.target].pos.lerp(ball.pos, 0.3)
	var sorted := _by_distance(mates, aim)
	for i in sorted.size():
		var s: SkaterState = sorted[i]
		var cmd: PlayerCommand = out[s.id]
		if i == 0:
			_go(s, aim, cmd, true)
		elif i == 1:
			_go(s, aim + Vector2(0, -6.0 * attack), cmd)
		elif i == 2:
			_go(s, Vector2(-9.0, aim.y), cmd)
		elif i == 3:
			_go(s, Vector2(9.0, aim.y), cmd)
		else:
			_go(s, own.lerp(aim, 0.35), cmd)


static func _own_possession(sim: MatchSim, out: Dictionary, team: int, attack: float, goal: Vector2, own: Vector2, mates: Array, foes: Array, ball: BallState, holder: int) -> void:
	var c: SkaterState = sim.skaters[holder]
	var foe := _nearest(c.pos, foes)
	var foe_dist: float = c.pos.distance_to(foe.pos)
	var dir := (goal - c.pos).normalized()
	for o: SkaterState in foes:
		var d := o.pos.distance_to(c.pos)
		if d < 5.0:
			var away := (c.pos - o.pos).normalized()
			dir += away * (5.0 - d) / 5.0 * 1.4
	var cmd: PlayerCommand = out[c.id]
	if Arena.in_zone(c.pos, c.team):
		var spot := goal + (goal - foe.pos).limit_length(2.5)
		_go(c, spot, cmd)
		cmd.brake = c.pos.distance_to(goal) > 3.0 and c.vel.dot(c.pos - goal) > 0
	else:
		cmd.move = dir.normalized()
		cmd.boost = foe_dist < 4.0 and c.boost > 30.0
		cmd.brake = c.pos.distance_to(goal) < 7.0 and c.vel.length() > 8.0
	cmd.do_evade = foe_dist < SimConfig.PUSH_RANGE + 0.6 and foe.push_cd <= 0
	if not Arena.in_zone(c.pos, c.team) and ball.carry_time >= SimConfig.AI_MIN_CARRY and foe_dist < 3.0:
		var best: SkaterState = null
		var best_open := 0.0
		for m: SkaterState in mates:
			if m.id == c.id or m.stun_time > 0:
				continue
			var open := c.pos.distance_to(_nearest(m.pos, foes).pos)
			if open > best_open:
				best_open = open
				best = m
		if best != null and best_open > foe_dist + 2.0 and _lane_clear(c.pos, best.pos, foes):
			cmd.do_pass = true
			cmd.move = (best.pos - c.pos).normalized()
	for s: SkaterState in mates:
		if s.id == c.id:
			continue
		var slot := Vector2.ZERO
		var idx := mates.filter(func(m): return m.id < s.id).size()
		match idx:
			0: slot = goal + Vector2(-8.0, -3.0 * attack)
			1: slot = goal + Vector2(8.0, -3.0 * attack)
			2: slot = c.pos.lerp(_nearest(c.pos, foes).pos, 0.6)
			_: slot = c.pos + Vector2(0, -7.0 * attack)
		var mcmd: PlayerCommand = out[s.id]
		_go(s, slot, mcmd)
		if _nearest(s.pos, foes).pos.distance_to(s.pos) < SimConfig.PUSH_RANGE:
			mcmd.do_push = true


static func _their_possession(sim: MatchSim, out: Dictionary, team: int, attack: float, goal: Vector2, own: Vector2, mates: Array, foes: Array, ball: BallState, holder: int) -> void:
	var c: SkaterState = sim.skaters[holder]
	var sorted := _by_distance(mates, c.pos)
	for i in sorted.size():
		var s: SkaterState = sorted[i]
		var cmd: PlayerCommand = out[s.id]
		if i == 0:
			_go(s, c.pos + c.vel * 0.25, cmd, true)
			cmd.boost = s.boost > 40.0 and s.pos.distance_to(c.pos) > 5.0
			if s.pos.distance_to(c.pos) < SimConfig.PUSH_RANGE and c.evade_time <= 0:
				cmd.do_push = true
		elif i == 1:
			_go(s, c.pos.lerp(Arena.zone_center(c.team), 0.35), cmd)
		elif i == 2:
			_go(s, own + Vector2(-4.0, 0), cmd)
		elif i == 3:
			_go(s, own + Vector2(4.0, 0), cmd)
		else:
			_go(s, own + Vector2(0, 7.0 * attack), cmd)


static func _lane_clear(from: Vector2, to: Vector2, foes: Array) -> bool:
	for o: SkaterState in foes:
		var closest := Geometry2D.get_closest_point_to_segment(o.pos, from, to)
		if o.pos.distance_to(closest) < 1.4:
			return false
	return true