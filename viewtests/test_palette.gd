extends Node
## Test for palette module (T-006).
## Verifies that all palette constants match the spec hex values.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func test_palette() -> void:
	# Load the palette module
	var palette_script := load("res://src/view/palette.gd")
	check(palette_script != null, "palette.gd failed to load")
	if palette_script == null:
		return

	# Check that the script has the class_name
	check_eq(palette_script.get_global_name(), "Palette", "Palette class_name")

	# Check each constant by accessing them through the script
	check_eq(palette_script.RIOT_PINK, Color("#FF2E91"), "RIOT_PINK")
	check_eq(palette_script.BLITZ_LIME, Color("#B7F52B"), "BLITZ_LIME")
	check_eq(palette_script.CHALK, Color("#F4F0E8"), "CHALK")
	check_eq(palette_script.BALL, Color("#36D9F2"), "BALL")
	check_eq(palette_script.SPLASH_DARK, Color("#101116"), "SPLASH_DARK")
	check_eq(palette_script.SKY, Color("#5FB4F0"), "SKY")
	check_eq(palette_script.FLOOR, Color("#34343C"), "FLOOR")