extends Node

func _ready() -> void:
	var vp := get_viewport()
	print("TEST Viewport: ", vp.get_visible_rect().size)

	var parent3d := Node3D.new()
	parent3d.name = "Parent3D"
	add_child(parent3d)

	# Fixed parent Control
	var parent_ctrl := Control.new()
	parent_ctrl.name = "ParentCtrl"
	parent3d.add_child(parent_ctrl)
	await get_tree().physics_frame
	parent_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await get_tree().physics_frame
	print("TEST ParentCtrl (fixed): size=", parent_ctrl.size)

	# Test A: PRESET_CENTER with set_anchors_preset BEFORE add_child (current code pattern)
	var box_a := VBoxContainer.new()
	box_a.name = "BoxA"
	box_a.custom_minimum_size = Vector2(400, 400)
	box_a.set_anchors_preset(Control.PRESET_CENTER)
	parent_ctrl.add_child(box_a)
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("TEST BoxA (preset CENTER before-add): pos=", box_a.position, " size=", box_a.size,
		" offsets=", box_a.get_offset(SIDE_LEFT), box_a.get_offset(SIDE_TOP), box_a.get_offset(SIDE_RIGHT), box_a.get_offset(SIDE_BOTTOM))

	# Test B: PRESET_CENTER with set_anchors_and_offsets_preset AFTER add_child
	var box_b := VBoxContainer.new()
	box_b.name = "BoxB"
	box_b.custom_minimum_size = Vector2(400, 400)
	parent_ctrl.add_child(box_b)
	await get_tree().physics_frame
	box_b.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("TEST BoxB (set_anchors_and_offsets CENTER after-add): pos=", box_b.position, " size=", box_b.size,
		" offsets=", box_b.get_offset(SIDE_LEFT), box_b.get_offset(SIDE_TOP), box_b.get_offset(SIDE_RIGHT), box_b.get_offset(SIDE_BOTTOM))

	# Test C: PRESET_CENTER with manual offsets for true centering
	var box_c := VBoxContainer.new()
	box_c.name = "BoxC"
	box_c.custom_minimum_size = Vector2(400, 400)
	box_c.set_anchors_preset(Control.PRESET_CENTER)
	parent_ctrl.add_child(box_c)
	await get_tree().physics_frame
	box_c.set_offset(SIDE_LEFT, -200.0)
	box_c.set_offset(SIDE_TOP, -200.0)
	box_c.set_offset(SIDE_RIGHT, 200.0)
	box_c.set_offset(SIDE_BOTTOM, 200.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("TEST BoxC (CENTER + manual offsets): pos=", box_c.position, " size=", box_c.size)

	get_tree().quit()
