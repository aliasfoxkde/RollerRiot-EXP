extends Node
## Test for track and skater palette migration (T-009).
## Verifies modules load, palette colours match constants, and non-palette
## track accents (inferno #FF6B35, skin #F4D7B0, star #FFD700) stay.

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


func test_palette_track() -> void:
	var palette_script := load("res://src/view/palette.gd")
	check(palette_script != null, "palette.gd failed to load")
	if palette_script == null:
		return

	# --- track_system.gd ---
	var track_script := load("res://src/view/track_system.gd")
	check(track_script != null and track_script.can_instantiate(), "track_system.gd failed to parse")
	if track_script == null or not track_script.can_instantiate():
		return

	var tracks = track_script.new()
	var classic = tracks.get_track("Classic Oval")
	check_eq(classic.accent_color, palette_script.RIOT_PINK, "classic accent should be Palette.RIOT_PINK")
	check_eq(classic.lane_color, palette_script.BLITZ_LIME, "classic lane should be Palette.BLITZ_LIME")

	var neon = tracks.get_track("Neon Circuit")
	check_eq(neon.accent_color, palette_script.BLITZ_LIME, "neon accent should be Palette.BLITZ_LIME")
	check_eq(neon.lane_color, palette_script.RIOT_PINK, "neon lane should be Palette.RIOT_PINK")

	var thunder = tracks.get_track("Thunder Dome")
	check_eq(thunder.accent_color, palette_script.BALL, "thunder accent should be Palette.BALL")
	check_eq(thunder.lane_color, palette_script.RIOT_PINK, "thunder lane should be Palette.RIOT_PINK")

	# Non-palette accents stay unchanged
	var inferno = tracks.get_track("Inferno Ring")
	check_eq(inferno.accent_color, Color("#FF6B35"), "inferno accent should stay #FF6B35")
	check_eq(inferno.lane_color, Color("#FFD700"), "inferno lane should stay #FFD700")

	# --- skater_view.gd ---
	var skater_script := load("res://src/view/skater_view.gd")
	check(skater_script != null and skater_script.can_instantiate(), "skater_view.gd failed to parse")
	if skater_script == null or not skater_script.can_instantiate():
		return

	# Team 0 skater (Skater0..Skater4) gets riot pink; team 1 gets blitz lime
	var parent0 := Node3D.new()
	parent0.name = "Skater0"
	add_child(parent0)
	var skater0 = skater_script.new()
	parent0.add_child(skater0)
	await get_tree().process_frame
	check_eq(skater0.team_color, palette_script.RIOT_PINK, "Skater0 team colour should be Palette.RIOT_PINK")

	var parent5 := Node3D.new()
	parent5.name = "Skater5"
	add_child(parent5)
	var skater5 = skater_script.new()
	parent5.add_child(skater5)
	await get_tree().process_frame
	check_eq(skater5.team_color, palette_script.BLITZ_LIME, "Skater5 team colour should be Palette.BLITZ_LIME")

	parent0.queue_free()
	parent5.queue_free()

	# --- migration contract: palette hex literals gone, non-palette ones stay ---
	var track_src := _read_source("res://src/view/track_system.gd")
	check(not track_src.contains("#FF2E91"), "track_system.gd still contains #FF2E91")
	check(not track_src.contains("#B7F52B"), "track_system.gd still contains #B7F52B")
	check(not track_src.contains("#36D9F2"), "track_system.gd still contains #36D9F2")
	check(track_src.contains("#FF6B35"), "track_system.gd should keep inferno #FF6B35")

	var skater_src := _read_source("res://src/view/skater_view.gd")
	check(not skater_src.contains("#FF2E91"), "skater_view.gd still contains #FF2E91")
	check(not skater_src.contains("#B7F52B"), "skater_view.gd still contains #B7F52B")
	check(not skater_src.contains("#36D9F2"), "skater_view.gd still contains #36D9F2")
	check(not skater_src.contains("#101116"), "skater_view.gd still contains #101116")
	check(skater_src.contains("#F4D7B0"), "skater_view.gd should keep skin #F4D7B0")
	check(skater_src.contains("#FFD700"), "skater_view.gd should keep star #FFD700")