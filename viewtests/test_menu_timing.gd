extends Node
## Test for menu timing (T-005).
## Verifies that the menu appears after the splash fade-out completes.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func test_menu_timing() -> void:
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

	# Check that timing constants exist
	check_eq(menu_instance.SPLASH_SECONDS, 2.0, "SPLASH_SECONDS constant")
	check_eq(menu_instance.FADE_SECONDS, 0.4, "FADE_SECONDS constant")
	check_eq(menu_instance.SHOT_THRESHOLD, 1.0, "SHOT_THRESHOLD constant")

	# Get the Splash and Menu nodes
	var splash: ColorRect = menu_instance.get_node_or_null("Splash")
	var menu: Control = menu_instance.get_node_or_null("Menu")
	check(splash != null, "Splash node not found")
	check(menu != null, "Menu node not found")
	if splash == null or menu == null:
		return

	# Initially, Menu should be hidden and Splash should be visible
	check_eq(menu.visible, false, "Menu should be hidden initially")
	check_eq(splash.visible, true, "Splash should be visible initially")

	# Drive splash_timer past SPLASH_SECONDS + FADE_SECONDS
	menu_instance.splash_timer = menu_instance.SPLASH_SECONDS + menu_instance.FADE_SECONDS + 0.1

	# Process a few frames to trigger the fade-out
	for i in range(10):
		await get_tree().process_frame

	# Wait for the fade-out tween to complete
	await get_tree().create_timer(menu_instance.FADE_SECONDS + 0.1).timeout

	# Now Menu should be visible and Splash should be hidden
	check_eq(menu.visible, true, "Menu should be visible after fade-out")
	check_eq(splash.visible, false, "Splash should be hidden after fade-out")

	menu_instance.queue_free()