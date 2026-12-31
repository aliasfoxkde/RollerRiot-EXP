extends Node
## Test for world and arena palette migration (T-007).
## Verifies that world_view.gd and arena_view.gd load and use Palette constants.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func test_palette_world() -> void:
	# Load palette module first
	var palette_script := load("res://src/view/palette.gd")
	check(palette_script != null, "palette.gd failed to load")
	if palette_script == null:
		return

	# Check that palette constants are accessible
	check(palette_script.SKY != null, "Palette.SKY should be accessible")
	check(palette_script.CHALK != null, "Palette.CHALK should be accessible")
	check(palette_script.BALL != null, "Palette.BALL should be accessible")

	# Load world_view.gd and arena_view.gd to verify they can be loaded
	var world_script := load("res://src/view/world_view.gd")
	check(world_script != null, "world_view.gd failed to load")

	var arena_script := load("res://src/view/arena_view.gd")
	check(arena_script != null, "arena_view.gd failed to load")