extends Node
## Test for licenses check (T-013).
## Verifies that assets/LICENSES.md exists and contains CC0 entries.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func test_licenses() -> void:
	# Check that the licenses file exists
	var licenses_path := "res://assets/LICENSES.md"
	var file := FileAccess.open(licenses_path, FileAccess.READ)
	check(file != null, "LICENSES.md should exist at %s" % licenses_path)
	if file == null:
		return

	# Check that the file is non-empty and mentions CC0
	var content := file.get_as_text()
	check(content.length() > 0, "LICENSES.md should be non-empty")
	check(content.contains("CC0"), "LICENSES.md should mention CC0 license")
	check(content.contains("skater.glb"), "LICENSES.md should list skater.glb")

	file.close()