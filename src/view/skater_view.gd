extends Node3D

var pelvis: Node3D
var torso: Node3D
var head: Node3D
var helmet: Node3D
var left_upper_leg: Node3D
var right_upper_leg: Node3D
var left_lower_leg: Node3D
var right_lower_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_skate: Node3D
var right_skate: Node3D
var team_color: Color
var role: int


func _ready() -> void:
	team_color = Color("#FF2E91") if get_parent().name.begins_with("Skater") and int(get_parent().name.substr(6)) < 5 else Color("#B7F52B")
	role = int(get_parent().name.substr(6)) % 5
	_build_figure()


func _build_figure() -> void:
	if ResourceLoader.exists("res://assets/models/skater.glb"):
		_load_model()
		return
	_build_primitive_figure()


var anim_player: AnimationPlayer
var anim_names: Dictionary = {}


func _load_model() -> void:
	var model: Node = load("res://assets/models/skater.glb").instantiate()
	add_child(model)
	anim_player = model.get_node_or_null("AnimationPlayer")
	if anim_player:
		print("AnimationPlayer found. Animations: ", anim_player.get_animation_list())
		_map_animations()
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = team_color
	body_mat.next_pass = load("res://src/view/outline.gdshader")
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color("#F4D7B0")
	skin_mat.next_pass = load("res://src/view/outline.gdshader")
	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color("#101116")
	dark_mat.next_pass = load("res://src/view/outline.gdshader")
	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color("#36D9F2")
	wheel_mat.next_pass = load("res://src/view/outline.gdshader")
	_apply_materials(model, body_mat, skin_mat, dark_mat, wheel_mat)


func _map_animations() -> void:
	if not anim_player:
		return
	var names := anim_player.get_animation_list()
	# Map to best available animations for roller derby
	if "Idle" in names:
		anim_names["idle"] = "Idle"
	if "Run" in names:
		anim_names["skate"] = "Run"
	elif "Walk" in names:
		anim_names["skate"] = "Walk"
	if "Punch" in names:
		anim_names["push"] = "Punch"
	elif "SwordSlash" in names:
		anim_names["push"] = "SwordSlash"
	if "Death" in names:
		anim_names["stunned"] = "Death"
	elif "Defeat" in names:
		anim_names["stunned"] = "Defeat"
	elif "RecieveHit" in names:
		anim_names["stunned"] = "RecieveHit"
	if "Victory" in names:
		anim_names["celebrate"] = "Victory"
	elif "Jump" in names:
		anim_names["celebrate"] = "Jump"
	print("Mapped animations: ", anim_names)


func _play_animation(state: SkaterState) -> void:
	if not anim_player or anim_names.is_empty():
		return
	var target := "idle"
	if state.stun_time > 0 and "stunned" in anim_names:
		target = "stunned"
	elif state.evade_time > 0 and "celebrate" in anim_names:
		target = "celebrate"
	elif state.push_cd > 0.3 and "push" in anim_names:
		target = "push"
	elif state.vel.length() > 1.0 and "skate" in anim_names:
		target = "skate"
	elif "idle" in anim_names:
		target = "idle"
	if target in anim_names:
		var anim_name: String = anim_names[target]
		if anim_player.current_animation != anim_name:
			anim_player.play(anim_name)


func _apply_materials(node: Node, body_mat: Material, skin_mat: Material, dark_mat: Material, wheel_mat: Material) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		# Tint existing materials with team color and add emission
		if mesh_node.material_override:
			var mat := mesh_node.material_override as StandardMaterial3D
			if mat:
				mat.albedo_color = mat.albedo_color.lerp(team_color, 0.4)
				mat.emission_enabled = true
				mat.emission = team_color
				mat.emission_energy_multiplier = 0.5
		elif mesh_node.mesh:
			# Apply body material to untextured meshes
			mesh_node.material_override = body_mat
	for child in node.get_children():
		_apply_materials(child, body_mat, skin_mat, dark_mat, wheel_mat)


func _build_primitive_figure() -> void:
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = team_color
	body_mat.next_pass = load("res://src/view/outline.gdshader")
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color("#F4D7B0")
	skin_mat.next_pass = load("res://src/view/outline.gdshader")
	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color("#101116")
	dark_mat.next_pass = load("res://src/view/outline.gdshader")
	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color("#36D9F2")
	wheel_mat.next_pass = load("res://src/view/outline.gdshader")

	pelvis = Node3D.new()
	pelvis.position = Vector3(0, 0.9, 0)
	add_child(pelvis)

	var pelvis_mesh := MeshInstance3D.new()
	var pelvis_box := BoxMesh.new()
	pelvis_box.size = Vector3(0.5, 0.3, 0.3)
	pelvis_mesh.mesh = pelvis_box
	pelvis_mesh.material_override = body_mat
	pelvis.add_child(pelvis_mesh)

	torso = Node3D.new()
	torso.position = Vector3(0, 0.3, 0)
	pelvis.add_child(torso)

	var torso_mesh := MeshInstance3D.new()
	var torso_box := BoxMesh.new()
	torso_box.size = Vector3(0.6, 0.5, 0.35)
	torso_mesh.mesh = torso_box
	torso_mesh.material_override = body_mat
	torso.add_child(torso_mesh)

	head = Node3D.new()
	head.position = Vector3(0, 0.4, 0)
	torso.add_child(head)

	var head_mesh := MeshInstance3D.new()
	var head_sphere := SphereMesh.new()
	head_sphere.radius = 0.18
	head_sphere.height = 0.36
	head_mesh.mesh = head_sphere
	head_mesh.material_override = skin_mat
	head.add_child(head_mesh)

	helmet = Node3D.new()
	helmet.position = Vector3(0, 0.1, 0)
	head.add_child(helmet)

	var helmet_mesh := MeshInstance3D.new()
	var helmet_sphere := SphereMesh.new()
	helmet_sphere.radius = 0.2
	helmet_sphere.height = 0.4
	helmet_mesh.mesh = helmet_sphere
	helmet_mesh.material_override = body_mat
	helmet.add_child(helmet_mesh)

	left_upper_leg = Node3D.new()
	left_upper_leg.position = Vector3(-0.15, -0.15, 0)
	pelvis.add_child(left_upper_leg)

	var lul_mesh := MeshInstance3D.new()
	var lul_box := BoxMesh.new()
	lul_box.size = Vector3(0.15, 0.35, 0.15)
	lul_mesh.mesh = lul_box
	lul_mesh.material_override = dark_mat
	left_upper_leg.add_child(lul_mesh)

	left_lower_leg = Node3D.new()
	left_lower_leg.position = Vector3(0, -0.35, 0)
	left_upper_leg.add_child(left_lower_leg)

	var lll_mesh := MeshInstance3D.new()
	var lll_box := BoxMesh.new()
	lll_box.size = Vector3(0.12, 0.35, 0.12)
	lll_mesh.mesh = lll_box
	lll_mesh.material_override = dark_mat
	left_lower_leg.add_child(lll_mesh)

	left_skate = Node3D.new()
	left_skate.position = Vector3(0, -0.35, 0)
	left_lower_leg.add_child(left_skate)

	var ls_mesh := MeshInstance3D.new()
	var ls_box := BoxMesh.new()
	ls_box.size = Vector3(0.15, 0.08, 0.3)
	ls_mesh.mesh = ls_box
	ls_mesh.material_override = dark_mat
	left_skate.add_child(ls_mesh)

	for i in 4:
		var wheel := MeshInstance3D.new()
		var ws := SphereMesh.new()
		ws.radius = 0.04
		ws.height = 0.08
		wheel.mesh = ws
		wheel.position = Vector3(0, -0.04, -0.1 + i * 0.066)
		wheel.material_override = wheel_mat
		left_skate.add_child(wheel)

	right_upper_leg = Node3D.new()
	right_upper_leg.position = Vector3(0.15, -0.15, 0)
	pelvis.add_child(right_upper_leg)

	var rul_mesh := MeshInstance3D.new()
	var rul_box := BoxMesh.new()
	rul_box.size = Vector3(0.15, 0.35, 0.15)
	rul_mesh.mesh = rul_box
	rul_mesh.material_override = dark_mat
	right_upper_leg.add_child(rul_mesh)

	right_lower_leg = Node3D.new()
	right_lower_leg.position = Vector3(0, -0.35, 0)
	right_upper_leg.add_child(right_lower_leg)

	var rll_mesh := MeshInstance3D.new()
	var rll_box := BoxMesh.new()
	rll_box.size = Vector3(0.12, 0.35, 0.12)
	rll_mesh.mesh = rll_box
	rll_mesh.material_override = dark_mat
	right_lower_leg.add_child(rll_mesh)

	right_skate = Node3D.new()
	right_skate.position = Vector3(0, -0.35, 0)
	right_lower_leg.add_child(right_skate)

	var rs_mesh := MeshInstance3D.new()
	var rs_box := BoxMesh.new()
	rs_box.size = Vector3(0.15, 0.08, 0.3)
	rs_mesh.mesh = rs_box
	rs_mesh.material_override = dark_mat
	right_skate.add_child(rs_mesh)

	for i in 4:
		var wheel := MeshInstance3D.new()
		var ws := SphereMesh.new()
		ws.radius = 0.04
		ws.height = 0.08
		wheel.mesh = ws
		wheel.position = Vector3(0, -0.04, -0.1 + i * 0.066)
		wheel.material_override = wheel_mat
		right_skate.add_child(wheel)

	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.35, 0.2, 0)
	torso.add_child(left_arm)

	var la_mesh := MeshInstance3D.new()
	var la_box := BoxMesh.new()
	la_box.size = Vector3(0.12, 0.4, 0.12)
	la_mesh.mesh = la_box
	la_mesh.material_override = skin_mat
	left_arm.add_child(la_mesh)

	right_arm = Node3D.new()
	right_arm.position = Vector3(0.35, 0.2, 0)
	torso.add_child(right_arm)

	var ra_mesh := MeshInstance3D.new()
	var ra_box := BoxMesh.new()
	ra_box.size = Vector3(0.12, 0.4, 0.12)
	ra_mesh.mesh = ra_box
	ra_mesh.material_override = skin_mat
	right_arm.add_child(ra_mesh)

	_apply_role_silhouette()


func _apply_role_silhouette() -> void:
	match role:
		0:  # Enforcer: wide shoulders
			(torso.get_child(0) as MeshInstance3D).mesh.size = Vector3(0.75, 0.5, 0.35)
		1:  # Jammer: slim with star helmet
			(torso.get_child(0) as MeshInstance3D).mesh.size = Vector3(0.5, 0.5, 0.3)
			var star := MeshInstance3D.new()
			var sm := ArrayMesh.new()
			var verts := PackedVector3Array([
				Vector3(0, 0.15, 0), Vector3(-0.05, 0.05, 0), Vector3(0.05, 0.05, 0),
				Vector3(-0.15, 0, 0), Vector3(0.15, 0, 0), Vector3(0, -0.05, 0),
			])
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = verts
			sm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			star.mesh = sm
			star.position = Vector3(0, 0.25, 0.15)
			var star_mat := StandardMaterial3D.new()
			star_mat.albedo_color = Color("#FFD700")
			star_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			star.material_override = star_mat
			helmet.add_child(star)
		2:  # Blocker: tall pads
			(torso.get_child(0) as MeshInstance3D).mesh.size = Vector3(0.6, 0.6, 0.35)
		3:  # Playmaker: visor
			var visor := MeshInstance3D.new()
			var vm := BoxMesh.new()
			vm.size = Vector3(0.25, 0.08, 0.05)
			visor.mesh = vm
			visor.position = Vector3(0, 0.05, 0.18)
			var visor_mat := StandardMaterial3D.new()
			visor_mat.albedo_color = Color("#36D9F2")
			visor_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			visor_mat.albedo_color.a = 0.7
			visor.material_override = visor_mat
			head.add_child(visor)
		4:  # Flex: plain
			pass


func update(state: SkaterState, delta: float) -> void:
	if anim_player and not anim_names.is_empty():
		_play_animation(state)
		return

	var speed := state.vel.length()
	var stride_freq := speed * 2.0
	var phase := float(Time.get_ticks_msec()) / 1000.0 * stride_freq

	if state.stun_time > 0:
		pelvis.rotation_degrees = Vector3(90, 0, 0)
		left_arm.rotation_degrees = Vector3(45, 0, 45)
		right_arm.rotation_degrees = Vector3(45, 0, -45)
		return
	elif state.evade_time > 0:
		pelvis.rotation_degrees = Vector3(0, phase * 720.0, 0)
		left_arm.rotation_degrees = Vector3(-90, 0, 0)
		right_arm.rotation_degrees = Vector3(-90, 0, 0)
		return
	else:
		pelvis.rotation_degrees = Vector3.ZERO

	var lean := clampf(speed / 10.0, 0.0, 0.3)
	torso.rotation_degrees = Vector3(lean * 30.0, 0, 0)

	if state.boosting:
		pelvis.position.y = 0.85
	else:
		pelvis.position.y = 0.9

	var leg_swing := sin(phase) * 30.0
	left_upper_leg.rotation_degrees = Vector3(leg_swing, 0, 0)
	right_upper_leg.rotation_degrees = Vector3(-leg_swing, 0, 0)
	left_lower_leg.rotation_degrees = Vector3(maxf(0, -leg_swing) * 0.5, 0, 0)
	right_lower_leg.rotation_degrees = Vector3(maxf(0, leg_swing) * 0.5, 0, 0)

	if state.push_cd > 0.3:
		left_arm.rotation_degrees = Vector3(-90, 0, 0)
		right_arm.rotation_degrees = Vector3(-90, 0, 0)
	else:
		var arm_swing := sin(phase + PI) * 20.0
		left_arm.rotation_degrees = Vector3(arm_swing, 0, 0)
		right_arm.rotation_degrees = Vector3(-arm_swing, 0, 0)