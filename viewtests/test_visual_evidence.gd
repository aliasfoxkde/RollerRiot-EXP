extends Node
## Test for visual evidence (T-010).
## Verifies that docs/evidence/visual-check.md exists and is non-empty.

var failures: Array[String] = []
var assertions := 0


func check(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append(message)


func test_visual_evidence() -> void:
	# Check that the evidence file exists
	var evidence_path := "res://docs/evidence/visual-check.md"
	var file := FileAccess.open(evidence_path, FileAccess.READ)
	check(file != null, "visual-check.md should exist at %s" % evidence_path)
	if file == null:
		return

	# Check that the file is non-empty
	var content := file.get_as_text()
	check(content.length() > 0, "visual-check.md should be non-empty")
	check(content.length() > 100, "visual-check.md should have substantial content (>100 chars)")

	# Check that it mentions key sections
	check(content.contains("Screenshots"), "visual-check.md should mention screenshots")
	check(content.contains("Reference"), "visual-check.md should mention reference comparison")
	check(content.contains("Verdict"), "visual-check.md should include verdicts")

	file.close()