extends Camera3D

var snapped := false


func _physics_process(delta: float) -> void:
	var main := get_parent()
	var h: Vector2 = main.sim.skaters[main.human_id].pos
	var wanted := Vector3(h.x, 9.0, h.y - 12.0)
	if not snapped:
		position = wanted
		snapped = true
	else:
		position = position.lerp(wanted, 1.0 - exp(-8.0 * delta))
	look_at(Vector3(position.x, 0, position.z + 18.0))
	make_current()