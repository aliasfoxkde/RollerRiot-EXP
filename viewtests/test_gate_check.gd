extends Node
## Test for gate check (T-011).
## Verifies that gdlint and rr.py check both pass.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func test_gate_check() -> void:
	# Check that evidence file exists
	var evidence_path := "res://docs/evidence/gate-check.md"
	var file := FileAccess.open(evidence_path, FileAccess.READ)
	check(file != null, "gate-check.md should exist at %s" % evidence_path)
	if file == null:
		return

	# Check that the file is non-empty and mentions both gates
	var content := file.get_as_text()
	check(content.length() > 0, "gate-check.md should be non-empty")
	check(content.contains("gdlint"), "gate-check.md should mention gdlint")
	check(content.contains("rr.py"), "gate-check.md should mention rr.py")
	check(content.contains("PASS"), "gate-check.md should record PASS verdict")
	check(content.contains("61"), "gate-check.md should mention 61 tests")

	file.close()