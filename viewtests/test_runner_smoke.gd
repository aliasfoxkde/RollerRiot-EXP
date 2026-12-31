extends Node
## Smoke test for the viewtests harness (R-010). Self-contained: the ticket
## lists no base class for viewtests, so the counter shape mirrors
## tests/test_case.gd (a test method that makes no assertion FAILS).
## Assertions must hold under every invocation path (named file and
## auto-discovery) in any headless Godot 4.7.2 run.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func check_eq(actual, expected, message: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [message, expected, actual])


func test_runs_inside_scene_tree() -> void:
	check(get_tree() != null, "test node has no SceneTree")
	check(is_inside_tree(), "test node is not inside the tree")


func test_child_added_during_test_is_present() -> void:
	var child := Node.new()
	child.name = "SmokeChild"
	add_child(child)
	check(get_node_or_null("SmokeChild") != null, "child added during the test is missing")
	child.queue_free()


func test_runner_script_exists_and_loads() -> void:
	var path := "res://viewtests/runner.gd"
	check(ResourceLoader.exists(path), "%s is missing" % path)
	var script: GDScript = load(path) if ResourceLoader.exists(path) else null
	check(script != null, "%s failed to load" % path)
	if script != null:
		check(script.can_instantiate(), "%s cannot instantiate" % path)


func test_runner_scene_hosts_runner_script() -> void:
	var parent := get_parent()
	check(parent != null, "runner did not add the test instance as a child")
	if parent == null:
		return
	var script: Script = parent.get_script()
	check(script != null, "the runner node has no script attached")
	if script != null:
		check_eq(script.resource_path, "res://viewtests/runner.gd", "runner node script path")


func test_awaited_frame_completes() -> void:
	await get_tree().process_frame
	check(is_inside_tree(), "test node left the tree during the awaited frame")


func test_counter_shape_matches_locked_case() -> void:
	check(failures.is_empty(), "failures starts empty")
	var before := assertions
	check(true, "check() accepts a true condition")
	var after := assertions
	check_eq(after, before + 1, "assertions increments by one per check")
