extends Node
## Diagnostic probe: instantiate main.tscn, wait frames, dump Menu/Splash node geometry.
## Run: godot --headless --path . res://docs/evidence/probe_menu.tscn

func _ready() -> void:
	var main: Node = load("res://src/view/main.tscn").instantiate()
	add_child(main)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var menu: Control = main.get_node("Menu")
	print("PROBE Menu: visible=", menu.visible,
		" anchors=", menu.get_anchor(SIDE_LEFT), menu.get_anchor(SIDE_TOP), menu.get_anchor(SIDE_RIGHT), menu.get_anchor(SIDE_BOTTOM),
		" offsets=", menu.get_offset(SIDE_LEFT), menu.get_offset(SIDE_TOP), menu.get_offset(SIDE_RIGHT), menu.get_offset(SIDE_BOTTOM),
		" pos=", menu.position, " size=", menu.size,
		" rect=", menu.get_global_rect(),
		" parent=", menu.get_parent(),
		" parent_rect=", menu.get_parent_area_size())

	var splash: Control = menu.get_node_or_null("Splash")
	if splash == null:
		print("PROBE Splash: MISSING")
	else:
		print("PROBE Splash: visible=", splash.visible,
			" anchors=", splash.get_anchor(SIDE_LEFT), splash.get_anchor(SIDE_TOP), splash.get_anchor(SIDE_RIGHT), splash.get_anchor(SIDE_BOTTOM),
			" pos=", splash.position, " size=", splash.size,
			" rect=", splash.get_global_rect(),
			" modulate=", splash.modulate,
			" color=", splash.color,
			" z=", splash.z_index, " z_as_relative=", splash.z_as_relative)

	var menu_box: Control = menu.get_node_or_null("Menu")
	if menu_box == null:
		print("PROBE MenuBox: MISSING")
	else:
		print("PROBE MenuBox: visible=", menu_box.visible,
			" anchors=", menu_box.get_anchor(SIDE_LEFT), menu_box.get_anchor(SIDE_TOP), menu_box.get_anchor(SIDE_RIGHT), menu_box.get_anchor(SIDE_BOTTOM),
			" pos=", menu_box.position, " size=", menu_box.size,
			" rect=", menu_box.get_global_rect())

	var vp := get_viewport()
	print("PROBE Viewport: size=", vp.get_visible_rect().size)

	# Check draw order: which child draws last (on top)?
	print("PROBE Menu children order: ", menu.get_children())

	# Check if WorldEnvironment is applying
	var wv: Node = main.get_node_or_null("WorldView")
	if wv:
		print("PROBE WorldView: visible=", wv.visible)
		for c in wv.get_children():
			if c is WorldEnvironment:
				var env: Environment = c.environment
				print("PROBE WorldEnv: env_bg_mode=", env.background_mode,
					" env_bg_color=", env.background_color)

	get_tree().quit()
