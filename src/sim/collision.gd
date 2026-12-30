class_name Collision


static func separate(skaters: Array) -> void:
	for i in skaters.size():
		for j in range(i + 1, skaters.size()):
			var a: SkaterState = skaters[i]
			var b: SkaterState = skaters[j]
			var d := b.pos - a.pos
			var dist := d.length()
			var min_dist := 2.0 * SimConfig.SKATER_RADIUS
			if dist >= min_dist:
				continue
			var n := d / dist if dist > 0.0001 else Vector2.RIGHT
			var overlap := min_dist - dist
			a.pos -= n * overlap * 0.5
			b.pos += n * overlap * 0.5
			var closing := (a.vel - b.vel).dot(n)
			if closing > 0:
				a.vel -= n * closing * 0.5
				b.vel += n * closing * 0.5