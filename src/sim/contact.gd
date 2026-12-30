class_name Contact


static func try_evade(s: SkaterState) -> bool:
	if s.stun_time > 0 or s.evade_cd > 0:
		return false
	s.evade_time = maxf(s.evade_time, SimConfig.EVADE_TIME)
	s.evade_cd = SimConfig.EVADE_COOLDOWN
	return true


static func try_push(attacker: SkaterState, skaters: Array, ball: BallState) -> int:
	if attacker.stun_time > 0 or attacker.push_cd > 0:
		return -1
	attacker.push_cd = SimConfig.PUSH_COOLDOWN

	var victim := -1
	var victim_dist := INF
	var range_reach: float = SimConfig.PUSH_RANGE * SimConfig.ROLE_PUSH[attacker.role]
	for s: SkaterState in skaters:
		if s.team == attacker.team or s.evade_time > 0:
			continue
		var to := s.pos - attacker.pos
		var d := to.length()
		if d > range_reach or d >= victim_dist:
			continue
		if attacker.facing.dot(to.normalized()) <= SimConfig.PUSH_CONE_DOT:
			continue
		victim_dist = d
		victim = s.id
	if victim == -1:
		return -1

	var v: SkaterState = skaters[victim]
	var dir := v.pos - attacker.pos
	if ball.mode == BallState.Mode.CARRIED and ball.carrier == victim and v.guard_time <= 0:
		v.guard_time = SimConfig.GUARD_RECOVER
		v.vel += dir * SimConfig.GUARD_KNOCKBACK
		return victim

	v.stun_time = SimConfig.PUSH_STUN
	v.vel += dir * SimConfig.PUSH_KNOCKBACK
	if ball.mode == BallState.Mode.CARRIED and ball.carrier == victim:
		Ball.drop(ball, v, dir)
	return victim