extends Node
## Test for menu buttons (T-003).
## Verifies that each button is fully inside the viewport, has the correct text,
## and that the pressed signal is wired to its handler.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func test_menu_buttons() -> void:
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

	# Get the Menu node
	var menu: Control = menu_instance.get_node_or_null("Menu")
	check(menu != null, "Menu node not found")
	if menu == null:
		return

	# Get viewport size
	var viewport_size: Vector2 = menu_instance.get_viewport().get_visible_rect().size
	check_eq(viewport_size, Vector2(1440, 810), "Viewport size")

	# Check that Menu has 4 buttons
	check_eq(menu.get_child_count(), 4, "Menu should have 4 buttons")

	# Expected button texts
	var expected_texts := ["START MATCH", "SELECT TRACK", "SETTINGS", "QUIT"]

	for i in range(menu.get_child_count()):
		var button: Button = menu.get_child(i)
		check(button is Button, "Child %d is not a Button" % i)
		if not (button is Button):
			continue

		# Check button text
		check_eq(button.text, expected_texts[i], "Button %d text" % i)

		# Check that button is fully inside viewport
		var button_rect := button.get_global_rect()
		check(button_rect.position.x >= 0.0, "Button %d left edge outside viewport" % i)
		check(button_rect.position.y >= 0.0, "Button %d top edge outside viewport" % i)
		check(button_rect.position.x + button_rect.size.x <= viewport_size.x, "Button %d right edge outside viewport" % i)
		check(button_rect.position.y + button_rect.size.y <= viewport_size.y, "Button %d bottom edge outside viewport" % i)

		# Check that pressed signal is wired (has at least one connection)
		var connections := button.pressed.get_connections()
		check(connections.size() > 0, "Button %d pressed signal not wired" % i)

	menu_instance.queue_free()