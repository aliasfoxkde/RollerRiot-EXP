class_name Ball


static func give(ball: BallState, s: SkaterState) -> void:
	ball.mode = BallState.Mode.CARRIED
	ball.carrier = s.id
	ball.passer = -1
	ball.target = -1
	ball.carry_time = 0.0
	ball.vel = Vector2.ZERO
	s.evade_time = maxf(s.evade_time, SimConfig.CATCH_PROTECT)


static func drop(ball: BallState, from: SkaterState, dir: Vector2) -> void:
	ball.mode = BallState.Mode.FREE
	ball.carrier = -1
	ball.pos = from.pos
	ball.vel = dir.normalized() * SimConfig.PUSH_BALL_SPEED
	ball.locked_id = from.id
	ball.locked_time = SimConfig.DROP_LOCKOUT


static func try_pickup(ball: BallState, skaters: Array) -> int:
	if ball.mode != BallState.Mode.FREE:
		return -1
	var best := -1
	var best_dist := INF
	for s: SkaterState in skaters:
		if s.stun_time > 0:
			continue
		if s.id == ball.locked_id and ball.locked_time > 0:
			continue
		var reach: float = SimConfig.PICKUP_RADIUS * SimConfig.ROLE_CATCH[s.role]
		var d := s.pos.distance_to(ball.pos)
		if d <= reach and d < best_dist:
			best_dist = d
			best = s.id
	if best == -1:
		return -1
	give(ball, skaters[best])
	return best


static func pick_target(passer: SkaterState, skaters: Array, aim: Vector2) -> int:
	var candidates: Array = []
	for s: SkaterState in skaters:
		if s.team != passer.team or s.id == passer.id or s.stun_time > 0:
			continue
		candidates.append(s)
	if candidates.is_empty():
		return -1
	var aim_dir := aim.normalized()
	var best := -1
	var best_score := -INF
	var fallback := -1
	var fallback_dist := INF
	for s: SkaterState in candidates:
		var to := s.pos - passer.pos
		if to.length() < 0.0001:
			continue
		var align := aim_dir.dot(to.normalized())
		var d := passer.pos.distance_to(s.pos)
		if d < fallback_dist:
			fallback_dist = d
			fallback = s.id
		if align > 0.3:
			var score := align - d * 0.01
			if score > best_score:
				best_score = score
				best = s.id
	return best if best != -1 else fallback


static func throw_to(ball: BallState, passer: SkaterState, target_id: int) -> bool:
	if ball.mode != BallState.Mode.CARRIED or ball.carrier != passer.id:
		return false
	if target_id < 0 or target_id == passer.id:
		return false
	ball.mode = BallState.Mode.FLIGHT
	ball.carrier = -1
	ball.passer = passer.id
	ball.target = target_id
	ball.flight_time = 0.0
	return true


static func step(ball: BallState, skaters: Array, dt: float) -> void:
	ball.locked_time = maxf(0.0, ball.locked_time - dt)
	if ball.mode == BallState.Mode.CARRIED:
		ball.carry_time += dt
		var carrier: SkaterState = skaters[ball.carrier]
		ball.pos = carrier.pos + carrier.facing * SimConfig.CARRY_DISTANCE
	elif ball.mode == BallState.Mode.FLIGHT:
		var target: SkaterState = skaters[ball.target]
		ball.vel = (target.pos - ball.pos).normalized() * SimConfig.PASS_SPEED
		ball.pos += ball.vel * dt
		ball.flight_time += dt
		var passer: SkaterState = skaters[ball.passer]
		var catcher := -1
		var best_dist := INF
		for s: SkaterState in skaters:
			if s.id == ball.passer or s.stun_time > 0:
				continue
			var reach := SimConfig.CATCH_RADIUS if s.team == passer.team else SimConfig.INTERCEPT_RADIUS
			reach *= SimConfig.ROLE_CATCH[s.role]
			var d := s.pos.distance_to(ball.pos)
			if d <= reach and d < best_dist:
				best_dist = d
				catcher = s.id
		if catcher != -1:
			give(ball, skaters[catcher])
		elif ball.flight_time >= SimConfig.FLIGHT_TIMEOUT:
			ball.mode = BallState.Mode.FREE
			ball.vel *= 0.3
	else:
		ball.pos += ball.vel * dt
		ball.vel = ball.vel.move_toward(Vector2.ZERO, SimConfig.FREE_BALL_DRAG * dt)
		ball.pos = Arena.clamp_point(ball.pos, 0.3)