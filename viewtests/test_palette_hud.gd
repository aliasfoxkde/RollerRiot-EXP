extends Node
## Test for HUD and minimap palette migration (T-008).
## Verifies hud.gd and minimap.gd parse, run, and no longer contain hex colour literals.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func _read_source(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()


func test_palette_hud() -> void:
	var palette_script := load("res://src/view/palette.gd")
	check(palette_script != null, "palette.gd failed to load")
	if palette_script == null:
		return

	# --- hud.gd ---
	var hud_script := load("res://src/view/hud.gd")
	check(hud_script != null and hud_script.can_instantiate(), "hud.gd failed to parse")
	if hud_script == null or not hud_script.can_instantiate():
		return

	var hud: CanvasLayer = hud_script.new()
	add_child(hud)
	await get_tree().process_frame

	# _layout() applies the palette colours; call it directly
	hud._layout()

	var clock_label: Label = hud.get_node("ClockLabel")
	check_eq(clock_label.get_theme_color("font_color"), palette_script.BLITZ_LIME, "clock font should be Palette.BLITZ_LIME")

	var target_label: Label = hud.get_node("TargetLabel")
	check_eq(target_label.get_theme_color("font_color"), palette_script.CHALK, "target font should be Palette.CHALK")

	var banner: Label = hud.get_node("Banner")
	check_eq(banner.get_theme_color("font_color"), palette_script.RIOT_PINK, "banner font should be Palette.RIOT_PINK")

	hud.queue_free()

	# --- minimap.gd ---
	var minimap_script := load("res://src/view/minimap.gd")
	check(minimap_script != null and minimap_script.can_instantiate(), "minimap.gd failed to parse")
	if minimap_script == null or not minimap_script.can_instantiate():
		return

	var minimap: Control = minimap_script.new()
	minimap.sim = MatchSim.new(1)
	add_child(minimap)
	await get_tree().process_frame

	# Headless mode skips the render pass, so trigger the draw notification; it must not crash
	minimap.notification(Control.NOTIFICATION_DRAW)

	minimap.queue_free()

	# --- migration contract: no hex colour literals remain ---
	var hud_src := _read_source("res://src/view/hud.gd")
	check(not hud_src.contains("Color(\"#"), "hud.gd still contains hex colour literals")

	var minimap_src := _read_source("res://src/view/minimap.gd")
	check(not minimap_src.contains("Color(\"#"), "minimap.gd still contains hex colour literals")