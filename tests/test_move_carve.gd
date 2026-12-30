extends "res://tests/cmd_case.gd"


func _drive(s: SkaterState, c: PlayerCommand, ticks: int) -> void:
	for i in ticks:
		Movement.step(s, c, SimConfig.DT)


func test_carving_turns_velocity_and_facing() -> void:
	var s := SkaterState.new(4)
	s.vel = Vector2(0, 10)
	_drive(s, command(Vector2(1, 0)), 60)
	check_eq(s.facing, Vector2(1, 0), "faces the steer direction")
	check(s.vel.x > 8.0, "now mostly moving along +x")
	check(absf(s.vel.y) < 1.0, "old momentum has bled off")


func test_stunned_skater_ignores_input() -> void:
	var s := SkaterState.new(4)
	s.stun_time = 0.5
	_drive(s, command(Vector2(0, 1)), 20)
	check_eq(s.vel, Vector2.ZERO, "cannot accelerate while stunned")
	_drive(s, command(Vector2(0, 1)), 30)
	check(s.vel.y > 1.0, "recovers")
