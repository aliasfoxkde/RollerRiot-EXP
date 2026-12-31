extends Node
## Test for splash screen (T-004).
## Verifies that Splash is opaque, covers the viewport, has the correct color,
## and that Menu is hidden during splash.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func test_splash() -> void:
	# Load the menu scene
	var menu_scene := load("res://src/view/menu.gd")
	check(menu_scene != null, "menu.gd failed to load")
	if menu_scene == null:
		return

	# Instantiate the menu
	var menu_instance = menu_scene.new()
	add_child(menu_instance)

	# Wait for _ready to run
	await get_tree().process_frame

	# Check child order: [Splash, Menu]
	check_eq(menu_instance.get_child_count(), 2, "Menu should have 2 children")
	if menu_instance.get_child_count() != 2:
		return

	var splash: ColorRect = menu_instance.get_child(0)
	var menu: Control = menu_instance.get_child(1)

	check_eq(splash.name, "Splash", "First child should be Splash")
	check_eq(menu.name, "Menu", "Second child should be Menu")

	# Check that Splash covers the viewport
	var viewport_size: Vector2 = menu_instance.get_viewport().get_visible_rect().size
	check_eq(splash.size, viewport_size, "Splash size should match viewport")

	# Check that Splash color is #101116
	check_eq(splash.color, Color("#101116"), "Splash color")

	# Check that Splash alpha is 1.0 (opaque)
	check_eq(splash.modulate.a, 1.0, "Splash alpha should be 1.0")

	# Check that Menu is hidden during splash
	check_eq(menu.visible, false, "Menu should be hidden during splash")

	menu_instance.queue_free()