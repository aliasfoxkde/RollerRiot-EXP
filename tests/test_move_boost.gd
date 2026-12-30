extends "res://tests/cmd_case.gd"


func _drive(s: SkaterState, c: PlayerCommand, ticks: int) -> void:
	for i in ticks:
		Movement.step(s, c, SimConfig.DT)


func test_boost_drains_speeds_up_and_recharges() -> void:
	var s := SkaterState.new(4)
	var c := command(Vector2(0, 1))
	c.boost = true
	_drive(s, c, 90)
	check(s.boosting, "boosting while held")
	check(s.vel.length() > 14.0, "faster than normal top speed")
	check_near(s.boost, 47.5, 1.0, "drains 35 per second")
	_drive(s, command(), 120)
	check(not s.boosting, "stops when released")
	check(s.boost > 65.0, "recharges")
