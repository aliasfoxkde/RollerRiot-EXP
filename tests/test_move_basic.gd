extends "res://tests/cmd_case.gd"


func _drive(s: SkaterState, c: PlayerCommand, ticks: int) -> void:
	for i in ticks:
		Movement.step(s, c, SimConfig.DT)


func test_accelerates_to_top_speed_and_no_further() -> void:
	var s := SkaterState.new(4)
	_drive(s, command(Vector2(0, 1)), 10)
	check(s.vel.y > 2.0 and s.vel.y < 6.0, "builds speed gradually, got %s" % s.vel.y)
	_drive(s, command(Vector2(0, 1)), 120)
	check_near(s.vel.length(), 11.0, 0.05, "flex top speed")
	check(s.pos.y > 10.0, "position advances")


func test_roles_differ() -> void:
	var jammer := SkaterState.new(0)
	var enforcer := SkaterState.new(1)
	_drive(jammer, command(Vector2(0, 1)), 120)
	_drive(enforcer, command(Vector2(0, 1)), 120)
	check(jammer.vel.length() > enforcer.vel.length() + 1.0, "jammer is faster")


func test_coasts_then_stops() -> void:
	var s := SkaterState.new(4)
	s.vel = Vector2(0, 10)
	_drive(s, command(), 60)
	check_near(s.vel.length(), 5.0, 0.1, "friction is 5 m/s per second")
	_drive(s, command(), 120)
	check_eq(s.vel, Vector2.ZERO, "comes to rest")


func test_brake_is_much_stronger_than_coasting() -> void:
	var s := SkaterState.new(4)
	s.vel = Vector2(0, 10)
	var c := command(Vector2(0, 1))
	c.brake = true
	_drive(s, c, 30)
	check_eq(s.vel, Vector2.ZERO, "10 m/s stops within half a second")
