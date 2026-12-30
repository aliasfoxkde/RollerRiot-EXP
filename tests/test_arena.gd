extends "res://tests/test_case.gd"


func test_zones() -> void:
	check_eq(Arena.zone_center(0), Vector2(0, 17), "team 0 attacks +y")
	check_eq(Arena.zone_center(1), Vector2(0, -17), "team 1 attacks -y")
	check(Arena.in_zone(Vector2(0, 17), 0), "centre is inside")
	check(not Arena.in_zone(Vector2(0, -17), 0), "other team's zone does not count")
	check(not Arena.in_zone(Vector2(6.1, 17), 0), "just outside the radius")


func test_clamp_walls_and_corners() -> void:
	check_eq(Arena.clamp_point(Vector2(3, 4), 0.6), Vector2(3, 4), "inside is unchanged")
	check_near(Arena.clamp_point(Vector2(40, 0), 0.6).x, 14.4, 0.001, "side wall")
	check_near(Arena.clamp_point(Vector2(0, -40), 0.6).y, -24.4, 0.001, "end wall")
	var corner := Arena.clamp_point(Vector2(40, 60), 0.6)
	check_near(corner.distance_to(Vector2(7, 17)), 7.4, 0.001, "rounded corner")


func test_confine_removes_only_outward_velocity() -> void:
	var s := SkaterState.new(0)
	s.pos = Vector2(20, 0)
	s.vel = Vector2(5, 3)
	Arena.confine(s)
	check_near(s.pos.x, 14.4, 0.001, "moved inside")
	check_near(s.vel.x, 0.0, 0.001, "outward speed removed")
	check_near(s.vel.y, 3.0, 0.001, "sliding speed kept")
