class_name Movement


static func step(s: SkaterState, cmd: PlayerCommand, dt: float) -> void:
	s.push_cd = maxf(0.0, s.push_cd - dt)
	s.evade_cd = maxf(0.0, s.evade_cd - dt)
	s.evade_time = maxf(0.0, s.evade_time - dt)
	s.guard_time = maxf(0.0, s.guard_time - dt)

	if s.stun_time > 0:
		s.stun_time = maxf(0.0, s.stun_time - dt)
		s.boosting = false
		s.vel *= maxf(0.0, 1.0 - SimConfig.STUN_DRAG * dt)
		s.pos += s.vel * dt
		return

	var move := cmd.move.limit_length(1.0)
	var pushing := move.length() > 0.1

	s.boosting = cmd.boost and s.boost > 0 and pushing
	if s.boosting:
		s.boost = maxf(0.0, s.boost - SimConfig.BOOST_DRAIN * dt)
	else:
		s.boost = minf(SimConfig.BOOST_MAX, s.boost + SimConfig.BOOST_RECHARGE * dt)

	var top: float = SimConfig.TOP_SPEED * SimConfig.ROLE_SPEED[s.role]
	var accel: float = SimConfig.ACCEL * SimConfig.ROLE_ACCEL[s.role]
	if s.boosting:
		top *= SimConfig.BOOST_SPEED_MULT
		accel *= SimConfig.BOOST_ACCEL_MULT

	if cmd.brake:
		s.vel = s.vel.move_toward(Vector2.ZERO, SimConfig.BRAKE * dt)
	elif pushing:
		s.vel += move * accel * dt
		var dir := move.normalized()
		var lateral := s.vel - dir * s.vel.dot(dir)
		s.vel -= lateral * minf(1.0, SimConfig.GRIP * dt)
		s.facing = dir
	else:
		s.vel = s.vel.move_toward(Vector2.ZERO, SimConfig.FRICTION * dt)

	if s.vel.length() > top:
		s.vel = s.vel.move_toward(s.vel.normalized() * top, SimConfig.BRAKE * dt)

	s.pos += s.vel * dt