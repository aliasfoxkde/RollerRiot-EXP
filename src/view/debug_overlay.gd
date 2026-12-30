extends CanvasLayer

var fps_label: Label
var debug_label: Label
var visible_debug := false
var frame_count := 0
var fps_time := 0.0
var current_fps := 0.0


func _ready() -> void:
	layer = 100
	
	fps_label = Label.new()
	fps_label.name = "FPSLabel"
	fps_label.position = Vector2(10, 10)
	fps_label.add_theme_font_size_override("font_size", 20)
	fps_label.add_theme_color_override("font_color", Color.WHITE)
	fps_label.add_theme_color_override("font_outline_color", Color.BLACK)
	fps_label.add_theme_constant_override("outline_size", 4)
	add_child(fps_label)
	
	debug_label = Label.new()
	debug_label.name = "DebugLabel"
	debug_label.position = Vector2(10, 40)
	debug_label.add_theme_font_size_override("font_size", 16)
	debug_label.add_theme_color_override("font_color", Color.WHITE)
	debug_label.add_theme_color_override("font_outline_color", Color.BLACK)
	debug_label.add_theme_constant_override("outline_size", 3)
	add_child(debug_label)
	
	visible_debug = false
	fps_label.visible = false
	debug_label.visible = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_toggle"):
		visible_debug = not visible_debug
		fps_label.visible = visible_debug
		debug_label.visible = visible_debug


func _process(delta: float) -> void:
	frame_count += 1
	fps_time += delta
	
	if fps_time >= 1.0:
		current_fps = frame_count / fps_time
		frame_count = 0
		fps_time = 0.0
	
	if visible_debug:
		fps_label.text = "FPS: %.1f" % current_fps
		debug_label.text = _build_debug_text()


func _build_debug_text() -> String:
	var main := get_parent()
	if not main or not main.sim:
		return ""
	
	var lines: Array[String] = []
	lines.append("Phase: %s" % main.sim.state.phase)
	lines.append("Clock: %.1f" % main.sim.state.clock)
	lines.append("Score: %d - %d" % [main.sim.state.score[0], main.sim.state.score[1]])
	lines.append("Ball Mode: %s" % main.sim.ball.mode)
	lines.append("Ball Pos: (%.1f, %.1f)" % [main.sim.ball.pos.x, main.sim.ball.pos.y])
	lines.append("Human ID: %d" % main.human_id)
	lines.append("Paused: %s" % str(main.paused))
	
	var skater: SkaterState = main.sim.skaters[main.human_id]
	lines.append("Skater Pos: (%.1f, %.1f)" % [skater.pos.x, skater.pos.y])
	lines.append("Skater Vel: (%.1f, %.1f)" % [skater.vel.x, skater.vel.y])
	lines.append("Boost: %.1f" % skater.boost)
	lines.append("Stunned: %s" % str(skater.stunned > 0))
	
	return "\n".join(lines)