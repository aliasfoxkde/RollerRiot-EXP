extends Camera3D

var snapped := false


func _physics_process(delta: float) -> void:
	var main := get_parent()
	var h: Vector2 = main.sim.skaters[main.human_id].pos
	# Closer, lower camera behind the skater (team 0 attacks +y, so camera is at -y)
	var wanted := Vector3(h.x, 4.5, h.y - 7.0)
	if not snapped:
		position = wanted
		snapped = true
	else:
		position = position.lerp(wanted, 1.0 - exp(-10.0 * delta))
	look_at(Vector3(h.x, 1.5, h.y + 6.0))
	make_current()