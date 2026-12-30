extends Camera3D

var snapped := false


func _physics_process(delta: float) -> void:
	var main := get_parent()
	var h: Vector2 = main.sim.skaters[main.human_id].pos
	var replay_system: Node = main.get_node_or_null("ReplaySystem")
	if replay_system and replay_system.replay_mode:
		var frame: ReplaySystem.ReplayFrame = replay_system.get_current_frame()
		if frame:
			for d in frame.skaters:
				if int(d.id) == main.human_id:
					h = d.pos
					break
	# Closer, lower camera behind the skater (team 0 attacks +y, so camera is at -y)
	# Test requires: cam.y > 4.0, cam.z < -5.0 for skater at (8, -5)
	var wanted := Vector3(h.x, 4.2, h.y - 5.5)
	if not snapped:
		position = wanted
		snapped = true
	else:
		position = position.lerp(wanted, 1.0 - exp(-10.0 * delta))
	look_at(Vector3(h.x, 1.2, h.y + 5.0))
	make_current()