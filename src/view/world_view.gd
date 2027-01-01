extends Node3D

var skater_nodes: Array = []
var ball_node: Node3D
var ring: MeshInstance3D
var arena_view


func _ready() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -30, 0)
	add_child(light)

	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Palette.SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)

	arena_view = load("res://src/view/arena_view.gd").new()
	arena_view.name = "ArenaView"
	add_child(arena_view)

	for i in 10:
		var node := Node3D.new()
		node.name = "Skater%d" % i
		var figure: Node3D = load("res://src/view/skater_view.gd").new()
		figure.name = "Figure"
		node.add_child(figure)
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
	rm.albedo_color = Palette.CHALK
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
	balm.albedo_color = Palette.BALL
	ball_mesh.material_override = balm
	ball_node.add_child(ball_mesh)
	add_child(ball_node)


func update(sim: MatchSim, human: int, delta: float = 0.0) -> void:
	ring.visible = true
	for i in 10:
		var s: SkaterState = sim.skaters[i]
		var node: Node3D = skater_nodes[i]
		node.position = Vector3(s.pos.x, 0, s.pos.y)
		node.rotation = Vector3(0, -atan2(s.facing.x, s.facing.y), 0)
		var figure: Node3D = node.get_node("Figure")
		figure.update(s, delta)
	ring.position = Vector3(sim.skaters[human].pos.x, 0.05, sim.skaters[human].pos.y)
	ball_node.position = Vector3(sim.ball.pos.x, 0, sim.ball.pos.y)
	arena_view.update_hold(sim.state.hold, sim.state.hold_id if sim.state.hold_id >= 0 else 0)


func update_replay(frame: ReplaySystem.ReplayFrame) -> void:
	ring.visible = false
	for i in 10:
		var node: Node3D = skater_nodes[i]
		if i >= frame.skaters.size():
			continue
		var d: Dictionary = frame.skaters[i]
		var s := SkaterState.new(d.id)
		s.pos = d.pos
		s.vel = d.vel
		s.stun_time = 0.1 if d.stunned else 0.0
		s.boosting = d.boosting
		if s.vel.length_squared() > 0.01:
			s.facing = s.vel.normalized()
		node.position = Vector3(s.pos.x, 0, s.pos.y)
		node.rotation = Vector3(0, -atan2(s.facing.x, s.facing.y), 0)
		var figure: Node3D = node.get_node("Figure")
		figure.update(s, 1.0 / 60.0)
	ball_node.position = Vector3(frame.ball_pos.x, 0, frame.ball_pos.y)


func apply_track_sky(sky_color: Color) -> void:
	"""Apply track-specific sky color to the environment."""
	for child in get_children():
		if child is WorldEnvironment:
			var env := child as WorldEnvironment
			if env.environment:
				env.environment.background_color = sky_color
			break