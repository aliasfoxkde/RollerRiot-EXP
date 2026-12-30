class_name Scoring


static func update_hold(state: MatchState, ball: BallState, skaters: Array, dt: float) -> int:
	if ball.mode != BallState.Mode.CARRIED:
		state.hold = 0.0
		state.hold_id = -1
		return -1
	var carrier: SkaterState = skaters[ball.carrier]
	if carrier.stun_time > 0 or not Arena.in_zone(carrier.pos, carrier.team):
		state.hold = 0.0
		state.hold_id = -1
		return -1
	if state.hold_id != carrier.id:
		state.hold = 0.0
		state.hold_id = carrier.id
	state.hold += dt
	if state.hold < SimConfig.HOLD_SECONDS - 0.0001:
		return -1
	state.hold = 0.0
	state.hold_id = -1
	return carrier.team