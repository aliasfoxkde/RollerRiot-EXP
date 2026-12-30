class_name BallState
extends RefCounted

enum Mode { FREE, CARRIED, FLIGHT }

var mode: Mode = Mode.FREE
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var carrier := -1
var passer := -1
var target := -1
var flight_time := 0.0
var carry_time := 0.0
var locked_id := -1
var locked_time := 0.0