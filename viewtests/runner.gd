extends Node
## Usage: godot --headless --fixed-fps 60 res://viewtests/runner.tscn -- test_a test_b
## With no names, every res://viewtests/test_*.gd is discovered (sorted) and run.
## A test script may define skip_reason(test_name) -> String; a non-empty reason
## reports the test as SKIP with that reason instead of silently passing it.


const TEST_DIR := "res://viewtests/"


func _ready() -> void:
	var passed := 0
	var failed := 0
	var skipped := 0
	for file in _test_names():
		var path := TEST_DIR + file
		var script: GDScript = load(path) if ResourceLoader.exists(path) else null
		if script == null or not script.can_instantiate():
			print("FAIL %s: cannot load (missing file or parse error)" % file)
			failed += 1
			continue
		var f_passed := 0
		var f_failed := 0
		for method in script.get_script_method_list():
			if not method.name.begins_with("test_"):
				continue
			var t = script.new()
			add_child(t)
			var reason := _skip_reason(t, method.name)
			if reason != "":
				skipped += 1
				print("SKIP %s.%s: %s" % [file, method.name, reason])
				t.queue_free()
				await get_tree().process_frame
				continue
			await t.call(method.name)
			if t.assertions == 0:
				t.failures.append("made no assertions (did the code crash?)")
			if t.failures.is_empty():
				f_passed += 1
				passed += 1
				print("PASS %s.%s" % [file, method.name])
			else:
				f_failed += 1
				failed += 1
				for f in t.failures:
					print("FAIL %s.%s: %s" % [file, method.name, f])
			t.queue_free()
			await get_tree().process_frame
		print("RESULT %s passed=%d failed=%d" % [file, f_passed, f_failed])
	var summary := "RESULT passed=%d failed=%d" % [passed, failed]
	if skipped > 0:
		summary += " skipped=%d" % skipped
	print(summary)
	get_tree().quit(1 if failed > 0 or passed == 0 else 0)


func _test_names() -> Array[String]:
	var names: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		names.append(arg if arg.ends_with(".gd") else arg + ".gd")
	if not names.is_empty():
		return names
	var dir := DirAccess.open(TEST_DIR.trim_suffix("/"))
	if dir == null:
		return names
	for entry in dir.get_files():
		if entry.begins_with("test_") and entry.ends_with(".gd"):
			names.append(entry)
	names.sort()
	return names


func _skip_reason(t: Node, test_name: String) -> String:
	if not t.has_method("skip_reason"):
		return ""
	var reason = t.call("skip_reason", test_name)
	if reason is String:
		return reason
	return ""
