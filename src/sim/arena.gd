class_name Arena


static func zone_center(team: int) -> Vector2:
	return Vector2(0, SimConfig.ZONE_OFFSET) if team == 0 else Vector2(0, -SimConfig.ZONE_OFFSET)


static func in_zone(pos: Vector2, team: int) -> bool:
	return pos.distance_to(zone_center(team)) <= SimConfig.ZONE_RADIUS


static func clamp_point(p: Vector2, margin: float) -> Vector2:
	var inner := Vector2(SimConfig.HALF_WIDTH - SimConfig.CORNER_RADIUS, SimConfig.HALF_LENGTH - SimConfig.CORNER_RADIUS)
	var c := p.clamp(-inner, inner)
	var d := p - c
	var limit := SimConfig.CORNER_RADIUS - margin
	if d.length() > limit:
		return c + d.normalized() * limit
	return p


static func confine(s: SkaterState) -> void:
	var fixed := clamp_point(s.pos, SimConfig.SKATER_RADIUS)
	if fixed != s.pos:
		var n := (s.pos - fixed).normalized()
		if s.vel.dot(n) > 0:
			s.vel -= n * s.vel.dot(n)
		s.pos = fixed