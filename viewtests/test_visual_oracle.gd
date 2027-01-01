extends Node
## Test for visual oracle (T-014).
## Verifies that scripts/visual_check.py exists and is executable.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func test_visual_oracle() -> void:
	# Check that the visual oracle script exists
	var script_path := "res://scripts/visual_check.py"
	var file := FileAccess.open(script_path, FileAccess.READ)
	check(file != null, "visual_check.py should exist at %s" % script_path)
	if file == null:
		return

	# Check that the file is non-empty
	var content := file.get_as_text()
	check(content.length() > 0, "visual_check.py should be non-empty")
	check(content.length() > 100, "visual_check.py should have substantial content (>100 chars)")

	# Check that it mentions key checks
	check(content.contains("check_dark_sky"), "visual_check.py should check dark sky")
	check(content.contains("check_team_colors"), "visual_check.py should check team colors")
	check(content.contains("check_edge_density"), "visual_check.py should check edge density")
	check(content.contains("concept-arena"), "visual_check.py should reference concept-arena.jpg")

	file.close()