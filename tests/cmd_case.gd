extends "res://tests/test_case.gd"


func command(move := Vector2.ZERO) -> PlayerCommand:
	var c := PlayerCommand.new()
	c.move = move
	return c
