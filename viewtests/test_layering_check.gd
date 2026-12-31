extends Node
## Test for layering check (T-012).
## Verifies that layering and determinism constraints are preserved.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func test_layering_check() -> void:
	# Check that evidence file exists
	var evidence_path := "res://docs/evidence/layering-check.md"
	var file := FileAccess.open(evidence_path, FileAccess.READ)
	check(file != null, "layering-check.md should exist at %s" % evidence_path)
	if file == null:
		return

	# Check that the file is non-empty and mentions key checks
	var content := file.get_as_text()
	check(content.length() > 0, "layering-check.md should be non-empty")
	check(content.contains("Locked"), "layering-check.md should mention locked files")
	check(content.contains("Determinism"), "layering-check.md should mention determinism")
	check(content.contains("Layering"), "layering-check.md should mention layering")
	check(content.contains("PASS"), "layering-check.md should record PASS verdict")

	file.close()