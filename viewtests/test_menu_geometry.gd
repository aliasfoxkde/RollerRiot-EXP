extends Node
## Test for menu geometry anchor fix (T-002).
## Verifies that Menu, Splash, and Title use set_anchors_and_offsets_preset
## and that Menu is centred with correct offsets.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func test_menu_geometry() -> void:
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

	# Check that Menu node exists
	var menu: Control = menu_instance.get_node_or_null("Menu")
	check(menu != null, "Menu node not found")
	if menu == null:
		return

	# Check that Menu is centred (offsets should be -200, -200, 200, 200)
	check_eq(menu.offset_left, -200.0, "Menu offset_left")
	check_eq(menu.offset_top, -200.0, "Menu offset_top")
	check_eq(menu.offset_right, 200.0, "Menu offset_right")
	check_eq(menu.offset_bottom, 200.0, "Menu offset_bottom")

	# Check that Menu centre is within 2px of viewport centre (720, 405)
	# The viewport is 1440x810, so centre is (720, 405)
	var viewport_size: Vector2 = menu_instance.get_viewport().get_visible_rect().size
	var expected_centre: Vector2 = viewport_size / 2.0
	var menu_centre: Vector2 = (menu.position + menu.size / 2.0)
	var centre_diff: float = (menu_centre - expected_centre).length()
	check(centre_diff <= 2.0, "Menu centre within 2px of viewport centre (diff: %.2f)" % centre_diff)

	# Check that Splash node exists and uses full rect
	var splash: Control = menu_instance.get_node_or_null("Splash")
	check(splash != null, "Splash node not found")
	if splash != null:
		check_eq(splash.offset_left, 0.0, "Splash offset_left")
		check_eq(splash.offset_top, 0.0, "Splash offset_top")
		check_eq(splash.offset_right, 0.0, "Splash offset_right")
		check_eq(splash.offset_bottom, 0.0, "Splash offset_bottom")

	# Check that Title node exists inside Splash and uses full rect
	var title: Control = splash.get_node_or_null("Title") if splash != null else null
	check(title != null, "Title node not found in Splash")
	if title != null:
		check_eq(title.offset_left, 0.0, "Title offset_left")
		check_eq(title.offset_top, 0.0, "Title offset_top")
		check_eq(title.offset_right, 0.0, "Title offset_right")
		check_eq(title.offset_bottom, 0.0, "Title offset_bottom")

	menu_instance.queue_free()