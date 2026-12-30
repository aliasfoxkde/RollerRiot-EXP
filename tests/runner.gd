extends Node
## Usage: godot --headless --fixed-fps 60 res://tests/runner.tscn -- test_a test_b


func _ready() -> void:
	var failed := 0
	var passed := 0
	for file in OS.get_cmdline_user_args():
		var path := "res://tests/%s.gd" % file
		var script: GDScript = load(path) if ResourceLoader.exists(path) else null
		if script == null or not script.can_instantiate():
			print("FAIL %s: cannot load (missing file or parse error)" % file)
			failed += 1
			continue
		for method in script.get_script_method_list():
			if not method.name.begins_with("test_"):
				continue
			var t = script.new()
			add_child(t)
			await t.call(method.name)
			if t.assertions == 0:
				t.failures.append("made no assertions (did the code crash?)")
			if t.failures.is_empty():
				passed += 1
				print("PASS %s.%s" % [file, method.name])
			else:
				failed += 1
				for f in t.failures:
					print("FAIL %s.%s: %s" % [file, method.name, f])
			t.queue_free()
			await get_tree().process_frame
	print("RESULT passed=%d failed=%d" % [passed, failed])
	get_tree().quit(1 if failed > 0 or passed == 0 else 0)
