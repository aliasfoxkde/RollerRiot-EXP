extends Node3D

var hold_ring: MeshInstance3D
var hold_ring_team := 0
var track_design: TrackSystem.TrackDesign


func _ready() -> void:
	if track_design == null:
		track_design = TrackSystem.new().available_tracks[0]
	_build_all()


func _build_all() -> void:
	_build_floor()
	_build_track_markings()
	_build_walls()
	_build_markings()
	_build_stands()
	_build_lights()
	_build_signs()
	_build_skyline()


func apply_track(track: TrackSystem.TrackDesign) -> void:
	track_design = track
	# Rebuild the arena with the new track colors
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_build_all()


func _build_floor() -> void:
	# Main track surface (dark asphalt with texture)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(SimConfig.HALF_WIDTH * 2.0, SimConfig.HALF_LENGTH * 2.0)
	plane.subdivide_width = 30
	plane.subdivide_depth = 30
	floor_mesh.mesh = plane
	var fm := StandardMaterial3D.new()
	fm.albedo_color = track_design.floor_color
	fm.metallic = 0.4
	fm.roughness = 0.6
	fm.albedo_texture = _create_track_texture()
	floor_mesh.material_override = fm
	add_child(floor_mesh)


func _create_track_texture() -> ImageTexture:
	# Create a simple procedural track texture with some variation
	var img := Image.create(512, 512, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42

	for y in 512:
		for x in 512:
			var noise := rng.randf() * 0.15
			var base := track_design.floor_color
			img.set_pixel(x, y, base.lightened(noise))

	return ImageTexture.create_from_image(img)


func _build_track_markings() -> void:
	# Track border (accent neon)
	var border_mat := StandardMaterial3D.new()
	border_mat.albedo_color = track_design.accent_color
	border_mat.emission_enabled = true
	border_mat.emission = track_design.accent_color
	border_mat.emission_energy_multiplier = 4.0
	border_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var hw := SimConfig.HALF_WIDTH
	var hl := SimConfig.HALF_LENGTH

	# Outer border lines
	for side in 4:
		var border := MeshInstance3D.new()
		var box := BoxMesh.new()
		match side:
			0:
				box.size = Vector3(hw * 2.0, 0.02, 0.3)
				border.position = Vector3(0, 0.02, hl)
			1:
				box.size = Vector3(hw * 2.0, 0.02, 0.3)
				border.position = Vector3(0, 0.02, -hl)
			2:
				box.size = Vector3(0.3, 0.02, hl * 2.0)
				border.position = Vector3(hw, 0.02, 0)
			3:
				box.size = Vector3(0.3, 0.02, hl * 2.0)
				border.position = Vector3(-hw, 0.02, 0)
		border.mesh = box
		border.material_override = border_mat
		add_child(border)

	# Lane markings (lane color)
	var lane_mat := StandardMaterial3D.new()
	lane_mat.albedo_color = track_design.lane_color
	lane_mat.emission_enabled = true
	lane_mat.emission = track_design.lane_color
	lane_mat.emission_energy_multiplier = 3.0
	lane_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for i in range(-2, 3):
		var lane := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.15, 0.015, SimConfig.HALF_LENGTH * 2.0 - 4.0)
		lane.mesh = box
		lane.position = Vector3(i * 5.0, 0.018, 0)
		lane.material_override = lane_mat
		add_child(lane)


func _build_walls() -> void:
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color("#0A0A12")
	wall_mat.metallic = 0.8
	wall_mat.roughness = 0.3
	var stripe_mat := StandardMaterial3D.new()
	stripe_mat.albedo_color = track_design.accent_color
	stripe_mat.emission_enabled = true
	stripe_mat.emission = track_design.accent_color
	stripe_mat.emission_energy_multiplier = 6.0
	stripe_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var hw := SimConfig.HALF_WIDTH
	var hl := SimConfig.HALF_LENGTH
	var cr := SimConfig.CORNER_RADIUS
	var wall_h := 1.2
	var t := 0.3

	var segments: Array = [
		[Vector3(0, wall_h * 0.5, hl + t * 0.5), Vector3(hw * 2.0 - cr * 2.0, wall_h, t)],
		[Vector3(0, wall_h * 0.5, -hl - t * 0.5), Vector3(hw * 2.0 - cr * 2.0, wall_h, t)],
		[Vector3(hw + t * 0.5, wall_h * 0.5, 0), Vector3(t, wall_h, hl * 2.0 - cr * 2.0)],
		[Vector3(-hw - t * 0.5, wall_h * 0.5, 0), Vector3(t, wall_h, hl * 2.0 - cr * 2.0)],
	]
	for seg in segments:
		var wall := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = seg[1]
		wall.mesh = box
		wall.position = seg[0]
		wall.material_override = wall_mat
		add_child(wall)
		var stripe := MeshInstance3D.new()
		var sbox := BoxMesh.new()
		sbox.size = Vector3(seg[1].x, 0.1, seg[1].z)
		stripe.mesh = sbox
		stripe.position = seg[0] + Vector3(0, wall_h * 0.5 + 0.05, 0)
		stripe.material_override = stripe_mat
		add_child(stripe)

	for corner in 4:
		var cx := hw - cr if corner % 2 == 0 else -hw + cr
		var cz := hl - cr if corner < 2 else -hl + cr
		# Corner posts instead of solid cylinders (solid cylinders block the view)
		var post := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.4
		cyl.bottom_radius = 0.5
		cyl.height = wall_h * 2.0
		post.mesh = cyl
		post.position = Vector3(cx, wall_h * 1.0, cz)
		post.material_override = wall_mat
		add_child(post)

		# Add neon ring around post
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.4
		torus.outer_radius = 0.6
		ring.mesh = torus
		ring.position = Vector3(cx, wall_h * 1.7, cz)
		var ring_mat := StandardMaterial3D.new()
		ring_mat.albedo_color = track_design.lane_color
		ring_mat.emission_enabled = true
		ring_mat.emission = track_design.lane_color
		ring_mat.emission_energy_multiplier = 5.0
		ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override = ring_mat
		add_child(ring)


func _build_markings() -> void:
	var line_mat := StandardMaterial3D.new()
	line_mat.albedo_color = Palette.CHALK
	line_mat.emission_enabled = true
	line_mat.emission = Palette.CHALK
	line_mat.emission_energy_multiplier = 2.0
	line_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Centre line (white)
	var centre_line := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.2, 0.008, SimConfig.HALF_LENGTH * 2.0)
	centre_line.mesh = box
	centre_line.position = Vector3(0, 0.015, 0)
	centre_line.material_override = line_mat
	add_child(centre_line)

	# Centre circle (white ring)
	var circle := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 2.85
	torus.outer_radius = 3.1
	circle.mesh = torus
	circle.position = Vector3(0, 0.015, 0)
	circle.material_override = line_mat
	add_child(circle)

	# Pivot line markers (small dashes across centre line)
	var pivot_mat := StandardMaterial3D.new()
	pivot_mat.albedo_color = track_design.accent_color
	pivot_mat.emission_enabled = true
	pivot_mat.emission = track_design.accent_color
	pivot_mat.emission_energy_multiplier = 3.0
	pivot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for i in range(-3, 4):
		var pivot_mark := MeshInstance3D.new()
		var pbox := BoxMesh.new()
		pbox.size = Vector3(1.5, 0.006, 0.1)
		pivot_mark.mesh = pbox
		pivot_mark.position = Vector3(0, 0.016, i * 6.0)
		pivot_mark.material_override = pivot_mat
		add_child(pivot_mark)

	for team in 2:
		var zone_col := track_design.accent_color if team == 0 else track_design.lane_color
		var centre := Arena.zone_center(team)
		var disc := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = SimConfig.ZONE_RADIUS
		cyl.bottom_radius = SimConfig.ZONE_RADIUS
		cyl.height = 0.005
		disc.mesh = cyl
		var dm := StandardMaterial3D.new()
		dm.albedo_color = zone_col
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.albedo_color.a = 0.4
		dm.emission_enabled = true
		dm.emission = zone_col
		dm.emission_energy_multiplier = 1.5
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		disc.material_override = dm
		disc.position = Vector3(0, 0.01, centre.y)
		add_child(disc)

		var ring := MeshInstance3D.new()
		var rt := TorusMesh.new()
		rt.inner_radius = SimConfig.ZONE_RADIUS - 0.15
		rt.outer_radius = SimConfig.ZONE_RADIUS
		ring.mesh = rt
		ring.position = Vector3(0, 0.015, centre.y)
		var rm := StandardMaterial3D.new()
		rm.albedo_color = zone_col
		rm.emission_enabled = true
		rm.emission = zone_col
		rm.emission_energy_multiplier = 2.0
		rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override = rm
		add_child(ring)

		var arrow := MeshInstance3D.new()
		var am := ArrayMesh.new()
		var verts := PackedVector3Array([
			Vector3(-0.8, 0, 0), Vector3(0.8, 0, 0), Vector3(0, 0, 1.6 * (1.0 if team == 0 else -1.0)),
		])
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		arrow.mesh = am
		arrow.position = Vector3(0, 0.013, centre.y * 0.55)
		var arm := StandardMaterial3D.new()
		arm.albedo_color = zone_col
		arm.emission_enabled = true
		arm.emission = zone_col
		arm.emission_energy_multiplier = 2.0
		arm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		arm.cull_mode = BaseMaterial3D.CULL_DISABLED
		arrow.material_override = arm
		add_child(arrow)

	hold_ring = MeshInstance3D.new()
	var ht := TorusMesh.new()
	ht.inner_radius = SimConfig.ZONE_RADIUS - 0.4
	ht.outer_radius = SimConfig.ZONE_RADIUS
	hold_ring.mesh = ht
	hold_ring.position = Vector3(0, 0.02, Arena.zone_center(0).y)
	var hm := StandardMaterial3D.new()
	hm.albedo_color = track_design.accent_color
	hm.emission_enabled = true
	hm.emission = track_design.accent_color
	hm.emission_energy_multiplier = 3.0
	hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hold_ring.material_override = hm
	hold_ring.visible = false
	add_child(hold_ring)


func _build_stands() -> void:
	var stand_mat := StandardMaterial3D.new()
	stand_mat.albedo_color = Color("#0F0F18")
	stand_mat.metallic = 0.7
	stand_mat.roughness = 0.4
	var hw := SimConfig.HALF_WIDTH
	var hl := SimConfig.HALF_LENGTH
	for side in 4:
		for step in 5:
			var stand := MeshInstance3D.new()
			var box := BoxMesh.new()
			var offset := 3.0 + step * 2.0
			var height := 1.2 + step * 1.0
			match side:
				0:
					box.size = Vector3(hw * 2.0 + offset * 2.0, height, 2.0)
					stand.position = Vector3(0, height * 0.5, hl + offset)
				1:
					box.size = Vector3(hw * 2.0 + offset * 2.0, height, 2.0)
					stand.position = Vector3(0, height * 0.5, -hl - offset)
				2:
					box.size = Vector3(2.0, height, hl * 2.0 + offset * 2.0)
					stand.position = Vector3(hw + offset, height * 0.5, 0)
				3:
					box.size = Vector3(2.0, height, hl * 2.0 + offset * 2.0)
					stand.position = Vector3(-hw - offset, height * 0.5, 0)
			stand.mesh = box
			stand.material_override = stand_mat
			add_child(stand)

	var crowd := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var crowd_mesh := BoxMesh.new()
	crowd_mesh.size = Vector3(0.4, 0.6, 0.4)
	var crowd_mat := StandardMaterial3D.new()
	crowd_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	crowd_mat.albedo_color = Color("#151520")
	mm.mesh = crowd_mesh
	crowd.material_override = crowd_mat

	# Increase crowd density based on track design
	var crowd_count := int(400 * track_design.crowd_density)
	mm.instance_count = crowd_count
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in crowd_count:
		var side := i % 4
		var step := rng.randf_range(0.0, 2.0)
		var pos := Vector3.ZERO
		match side:
			0: pos = Vector3(rng.randf_range(-hw, hw), 1.2 + step * 0.6, hl + 2.0 + step * 1.5)
			1: pos = Vector3(rng.randf_range(-hw, hw), 1.2 + step * 0.6, -hl - 2.0 - step * 1.5)
			2: pos = Vector3(hw + 2.0 + step * 1.5, 1.2 + step * 0.6, rng.randf_range(-hl, hl))
			3: pos = Vector3(-hw - 2.0 - step * 1.5, 1.2 + step * 0.6, rng.randf_range(-hl, hl))
		mm.set_instance_transform(i, Transform3D(Basis(), pos))

		# More varied crowd colors: team colors, neutral, and random
		var color_roll := rng.randf()
		var crowd_color: Color
		if color_roll < 0.3:
			crowd_color = track_design.accent_color  # Team color
		elif color_roll < 0.6:
			crowd_color = track_design.lane_color  # Lane color
		else:
			crowd_color = Color.from_hsv(rng.randf(), 0.8, 0.95)  # Random
		mm.set_instance_color(i, crowd_color)
	crowd.multimesh = mm
	add_child(crowd)


func _build_lights() -> void:
	var tower_mat := StandardMaterial3D.new()
	tower_mat.albedo_color = Color("#0A0A12")
	tower_mat.metallic = 0.8
	tower_mat.roughness = 0.3
	var lamp_mat := StandardMaterial3D.new()
	lamp_mat.albedo_color = Color("#FFF8E0")
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color("#FFF8E0")
	lamp_mat.emission_energy_multiplier = 6.0
	lamp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var hw := SimConfig.HALF_WIDTH
	var hl := SimConfig.HALF_LENGTH
	for corner in 4:
		var x := hw + 5.0 if corner % 2 == 0 else -hw - 5.0
		var z := hl + 5.0 if corner < 2 else -hl - 5.0
		var tower := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.3
		cyl.bottom_radius = 0.4
		cyl.height = 12.0
		tower.mesh = cyl
		tower.position = Vector3(x, 6.0, z)
		tower.material_override = tower_mat
		add_child(tower)
		var lamp := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.7
		sph.height = 1.4
		lamp.mesh = sph
		lamp.position = Vector3(x, 12.2, z)
		lamp.material_override = lamp_mat
		add_child(lamp)


func _build_signs() -> void:
	var sign_mat := StandardMaterial3D.new()
	sign_mat.albedo_color = Color("#0A0A12")
	sign_mat.metallic = 0.7
	sign_mat.roughness = 0.4
	var text_mat := StandardMaterial3D.new()
	text_mat.albedo_color = track_design.accent_color
	text_mat.emission_enabled = true
	text_mat.emission = track_design.accent_color
	text_mat.emission_energy_multiplier = 4.0
	text_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var hl := SimConfig.HALF_LENGTH
	for end in 2:
		var z := hl + 6.0 if end == 0 else -hl - 6.0
		var board := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(16.0, 3.0, 0.5)
		board.mesh = box
		board.position = Vector3(0, 8.0, z)
		board.material_override = sign_mat
		add_child(board)
		var label := Label3D.new()
		label.text = "ROLLER RIOT"
		label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		label.font_size = 120
		label.pixel_size = 0.05
		label.outline_size = 32
		label.modulate = track_design.accent_color
		label.no_depth_test = true
		label.position = Vector3(0, 8.0, z + (0.3 if end == 0 else -0.3))
		# Far sign (end 0) faces -z toward camera; near sign (end 1) faces +z
		label.rotation_degrees = Vector3(0, 180.0 if end == 0 else 0.0, 0)
		add_child(label)


func _build_skyline() -> void:
	var skyline_mat := StandardMaterial3D.new()
	skyline_mat.albedo_color = Color("#151F2E")
	skyline_mat.metallic = 0.5
	skyline_mat.roughness = 0.6
	var rng := RandomNumberGenerator.new()
	rng.seed = 7

	# Scale building count by skyline density
	var building_count := int(50 * track_design.skyline_density)
	for i in building_count:
		var building := MeshInstance3D.new()
		var box := BoxMesh.new()
		var w := rng.randf_range(6.0, 15.0)
		var h := rng.randf_range(12.0, 35.0)
		box.size = Vector3(w, h, w)
		building.mesh = box
		var angle := rng.randf_range(0.0, TAU)
		var dist := rng.randf_range(90.0, 160.0)
		building.position = Vector3(cos(angle) * dist, h * 0.5, sin(angle) * dist)
		building.material_override = skyline_mat
		add_child(building)

		# Add some lit windows (more likely with higher density)
		if rng.randf() > (0.3 / track_design.skyline_density):
			var window_mat := StandardMaterial3D.new()
			window_mat.albedo_color = Color("#FFF8E0")
			window_mat.emission_enabled = true
			window_mat.emission = Color("#FFF8E0")
			window_mat.emission_energy_multiplier = 4.0
			window_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

			var window := MeshInstance3D.new()
			var wbox := BoxMesh.new()
			wbox.size = Vector3(w * 0.5, h * 0.2, 0.2)
			window.mesh = wbox
			window.position = Vector3(
				cos(angle) * dist + rng.randf_range(-w*0.4, w*0.4),
				h * rng.randf_range(0.2, 0.8),
				sin(angle) * dist + rng.randf_range(-w*0.4, w*0.4)
			)
			window.material_override = window_mat
			add_child(window)


func update_hold(hold: float, team: int) -> void:
	if hold > 0:
		hold_ring.visible = true
		hold_ring.position = Vector3(0, 0.02, Arena.zone_center(team).y)
		var scale := hold / SimConfig.HOLD_SECONDS
		hold_ring.scale = Vector3(scale, 1.0, scale)
	else:
		hold_ring.visible = false