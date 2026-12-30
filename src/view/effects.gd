extends Node3D

var reduce_motion := false
var camera: Camera3D
var shake_time := 0.0
var shake_intensity := 0.0


func _ready() -> void:
	camera = get_parent().get_node("Camera")


func update(sim: MatchSim, delta: float) -> void:
	for event in sim.events:
		match event.type:
			"push":
				_burst(sim.skaters[event.id].pos)
				_impact_sparks(sim.skaters[event.id].pos)
				if not reduce_motion:
					shake_time = 0.15
					shake_intensity = 0.3
			"pickup":
				_ring(sim.skaters[event.id].pos)
			"goal":
				_confetti()
				if not reduce_motion:
					shake_time = 0.3
					shake_intensity = 0.5
	for s: SkaterState in sim.skaters:
		if s.boosting:
			_boost_trail(s.pos)
			if randf() > 0.5:
				_speed_lines(s.pos)

	if shake_time > 0:
		shake_time -= delta
		camera.position += Vector3(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity),
			0
		)


func _burst(pos: Vector2) -> void:
	var burst := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	burst.mesh = sphere
	burst.position = Vector3(pos.x, 1.0, pos.y)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#FFD700")
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.8
	burst.material_override = mat
	add_child(burst)
	var tween := create_tween()
	tween.tween_property(burst, "scale", Vector3(2, 2, 2), 0.3)
	tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.3)
	tween.tween_callback(burst.queue_free)


func _ring(pos: Vector2) -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.3
	torus.outer_radius = 0.4
	ring.mesh = torus
	ring.position = Vector3(pos.x, 0.5, pos.y)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#36D9F2")
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.9
	ring.material_override = mat
	add_child(ring)
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector3(3, 3, 3), 0.4)
	tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.4)
	tween.tween_callback(ring.queue_free)


func _confetti() -> void:
	for i in 30:
		var confetti := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.1, 0.1, 0.02)
		confetti.mesh = box
		confetti.position = Vector3(randf_range(-5, 5), randf_range(8, 12), randf_range(-5, 5))
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.from_hsv(randf(), 0.8, 0.9)
		confetti.material_override = mat
		add_child(confetti)
		var tween := create_tween()
		tween.tween_property(confetti, "position:y", 0.0, randf_range(1.0, 2.0))
		tween.parallel().tween_property(confetti, "rotation_degrees:x", randf_range(0, 360), 1.0)
		tween.tween_callback(confetti.queue_free)


func _boost_trail(pos: Vector2) -> void:
	if randf() > 0.3:
		return
	var trail := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.15
	sphere.height = 0.3
	trail.mesh = sphere
	trail.position = Vector3(pos.x, 0.5, pos.y)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#FF6B35")
	mat.emission_enabled = true
	mat.emission = Color("#FF6B35")
	mat.emission_energy_multiplier = 2.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.6
	trail.material_override = mat
	add_child(trail)
	var tween := create_tween()
	tween.tween_property(trail, "scale", Vector3(0.1, 0.1, 0.1), 0.3)
	tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.3)
	tween.tween_callback(trail.queue_free)


func _impact_sparks(pos: Vector2) -> void:
	for i in 8:
		var spark := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.05, 0.05, 0.05)
		spark.mesh = box
		spark.position = Vector3(pos.x, 1.0, pos.y)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#FFD700")
		mat.emission_enabled = true
		mat.emission = Color("#FFD700")
		mat.emission_energy_multiplier = 3.0
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = 0.9
		spark.material_override = mat
		add_child(spark)
		var angle := randf() * TAU
		var speed := randf_range(3.0, 6.0)
		var tween := create_tween()
		tween.tween_property(spark, "position", Vector3(
			pos.x + cos(angle) * speed,
			1.0 + randf_range(0, 2),
			pos.y + sin(angle) * speed
		), 0.3)
		tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.3)
		tween.tween_callback(spark.queue_free)


func _speed_lines(pos: Vector2) -> void:
	# Create speed lines radiating from skater when boosting
	for i in 6:
		var line := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.05, 0.05, 1.5)
		line.mesh = box
		var angle := (i / 6.0) * TAU
		line.position = Vector3(
			pos.x + cos(angle) * 1.0,
			0.8,
			pos.y + sin(angle) * 1.0
		)
		line.rotation_degrees = Vector3(90, rad_to_deg(angle), 0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#FF6B35")
		mat.emission_enabled = true
		mat.emission = Color("#FF6B35")
		mat.emission_energy_multiplier = 2.0
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = 0.7
		line.material_override = mat
		add_child(line)
		var tween := create_tween()
		tween.tween_property(line, "scale", Vector3(0.1, 0.1, 0.1), 0.2)
		tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.2)
		tween.tween_callback(line.queue_free)


func _powerup_glow(pos: Vector2, color: Color) -> void:
	# Create glowing aura around powerup
	var glow := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.8
	sphere.height = 1.6
	glow.mesh = sphere
	glow.position = Vector3(pos.x, 1.0, pos.y)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 3.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.4
	glow.material_override = mat
	add_child(glow)
	var tween := create_tween()
	tween.set_loops()
	tween.tween_property(glow, "scale", Vector3(1.2, 1.2, 1.2), 0.5)
	tween.tween_property(glow, "scale", Vector3(1.0, 1.0, 1.0), 0.5)