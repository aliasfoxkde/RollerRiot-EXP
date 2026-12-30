class_name SkaterState
extends RefCounted

var id: int
var team: int
var role: int
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var facing := Vector2.UP
var boost := SimConfig.BOOST_MAX
var boosting := false
var push_cd := 0.0
var evade_cd := 0.0
var evade_time := 0.0
var stun_time := 0.0
var guard_time := 0.0


func _init(p_id := 0) -> void:
	id = p_id
	team = 0 if p_id < 5 else 1
	role = p_id % 5
	facing = Vector2(0, 1) if team == 0 else Vector2(0, -1)