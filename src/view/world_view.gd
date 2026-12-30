extends Node3D

var skater_nodes: Array = []
var ball_node: Node3D
var ring: MeshInstance3D


func _ready() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(SimConfig.HALF_WIDTH * 2.0, SimConfig.HALF_LENGTH * 2.0)
	floor_mesh.mesh = plane
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color("#34343C")
	floor_mesh.material_override = fm
	add_child(floor_mesh)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -30, 0)
	add_child(light)

	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#5FB4F0")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)

	for team in 2:
		var disc := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = SimConfig.ZONE_RADIUS
		cyl.bottom_radius = SimConfig.ZONE_RADIUS
		cyl.height = 0.005
		disc.mesh = cyl
		var dm := StandardMaterial3D.new()
		dm.albedo_color = Color("#FF2E91") if team == 0 else Color("#B7F52B")
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.albedo_color.a = 0.35
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		disc.material_override = dm
		disc.position = Vector3(0, 0.01, Arena.zone_center(team).y)
		add_child(disc)

	var line := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.15, 0.005, SimConfig.HALF_LENGTH * 2.0)
	line.mesh = box
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color("#F4F0E8")
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.material_override = lm
	line.position = Vector3(0, 0.012, 0)
	add_child(line)

	for i in 10:
		var s := SkaterState.new(i)
		var node := Node3D.new()
		node.name = "Skater%d" % i
		var body := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.height = 1.8
		cap.radius = 0.45
		body.mesh = cap
		body.position = Vector3(0, 0.9, 0)
		var bm := StandardMaterial3D.new()
		bm.albedo_color = Color("#FF2E91") if i < 5 else Color("#B7F52B")
		body.material_override = bm
		node.add_child(body)
		var nose := MeshInstance3D.new()
		var nbox := BoxMesh.new()
		nbox.size = Vector3(0.3, 0.3, 0.5)
		nose.mesh = nbox
		nose.position = Vector3(0, 1.2, 0.55)
		nose.material_override = bm
		node.add_child(nose)
		var label := Label3D.new()
		label.text = SimConfig.ROLE_NAMES[i % 5].substr(0, 1)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 96
		label.pixel_size = 0.006
		label.outline_size = 24
		label.position = Vector3(0, 2.4, 0)
		node.add_child(label)
		add_child(node)
		skater_nodes.append(node)

	ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.7
	torus.outer_radius = 0.85
	ring.mesh = torus
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color("#F4F0E8")
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = rm
	ring.position = Vector3(0, 0.05, 0)
	add_child(ring)

	ball_node = Node3D.new()
	ball_node.name = "Ball"
	var ball_mesh := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.35
	sph.height = 0.7
	ball_mesh.mesh = sph
	ball_mesh.position = Vector3(0, 0.4, 0)
	var balm := StandardMaterial3D.new()
	balm.albedo_color = Color("#36D9F2")
	ball_mesh.material_override = balm
	ball_node.add_child(ball_mesh)
	add_child(ball_node)


func update(sim: MatchSim, human: int) -> void:
	for i in 10:
		var s: SkaterState = sim.skaters[i]
		var node: Node3D = skater_nodes[i]
		node.position = Vector3(s.pos.x, 0, s.pos.y)
		node.rotation = Vector3(0, -atan2(s.facing.x, s.facing.y), 0)
	ring.position = Vector3(sim.skaters[human].pos.x, 0.05, sim.skaters[human].pos.y)
	ball_node.position = Vector3(sim.ball.pos.x, 0, sim.ball.pos.y)