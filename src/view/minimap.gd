extends Control

var sim: MatchSim
var human_id := 0


func _ready() -> void:
	custom_minimum_size = Vector2(150, 250)


func _draw() -> void:
	if not sim:
		return
	var scale := 4.0
	var centre := size * 0.5
	var to_screen := func(p: Vector2) -> Vector2:
		return centre + Vector2(-p.x * scale, -p.y * scale)

	draw_rect(Rect2(centre + Vector2(-SimConfig.HALF_WIDTH * scale, -SimConfig.HALF_LENGTH * scale), Vector2(SimConfig.HALF_WIDTH * 2.0 * scale, SimConfig.HALF_LENGTH * 2.0 * scale)), Palette.SPLASH_DARK, false, 2.0)
	for team in 2:
		var zone_col: Color = Palette.RIOT_PINK if team == 0 else Palette.BLITZ_LIME
		zone_col.a = 0.35
		draw_circle(to_screen.call(Arena.zone_center(team)), SimConfig.ZONE_RADIUS * scale, zone_col)
	for s: SkaterState in sim.skaters:
		var col := Palette.RIOT_PINK if s.team == 0 else Palette.BLITZ_LIME
		if s.id == human_id:
			col = col.lightened(0.4)
		draw_circle(to_screen.call(s.pos), 4.0, col)
	draw_circle(to_screen.call(sim.ball.pos), 3.0, Palette.BALL)


func _process(_delta: float) -> void:
	queue_redraw()