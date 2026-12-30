extends "res://tests/test_case.gd"


func test_skater_ids_teams_roles() -> void:
	for i in 10:
		var s := SkaterState.new(i)
		check_eq(s.id, i, "id")
		check_eq(s.team, 0 if i < 5 else 1, "team of %d" % i)
		check_eq(s.role, i % 5, "role of %d" % i)
	check_eq(SkaterState.new(0).facing, Vector2(0, 1), "team 0 faces +y")
	check_eq(SkaterState.new(5).facing, Vector2(0, -1), "team 1 faces -y")


func test_command_defaults_are_idle() -> void:
	var c := PlayerCommand.new()
	check_eq(c.move, Vector2.ZERO, "move")
	check(not (c.boost or c.brake or c.do_push or c.do_pass or c.do_evade), "all buttons start false")
