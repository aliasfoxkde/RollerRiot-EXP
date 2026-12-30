extends "res://tests/test_case.gd"


func test_overlapping_skaters_are_pushed_apart() -> void:
	var a := SkaterState.new(0)
	var b := SkaterState.new(5)
	a.pos = Vector2(0, 0)
	b.pos = Vector2(0.4, 0)
	a.vel = Vector2(4, 0)
	b.vel = Vector2(-4, 0)
	Collision.separate([a, b])
	check_near(a.pos.distance_to(b.pos), 1.2, 0.001, "no overlap left")
	check(a.vel.x <= 0.001 and b.vel.x >= -0.001, "no longer closing")


func test_identical_positions_do_not_produce_nan() -> void:
	var a := SkaterState.new(0)
	var b := SkaterState.new(1)
	Collision.separate([a, b])
	check(a.pos.is_finite() and b.pos.is_finite(), "finite")
	check(a.pos != b.pos, "separated")
