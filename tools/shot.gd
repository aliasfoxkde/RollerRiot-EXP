extends Node
## Screenshot tool. Run:  godot --path . --resolution 1440x810 res://tools/shot.tscn
## Saves shots/shot_<seconds>.png. A human (or a vision model) must LOOK at them.

const TIMES := [1.0, 6.0, 15.0]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots")
	add_child(load("res://src/view/main.tscn").instantiate())
	var waited := 0.0
	for t: float in TIMES:
		await get_tree().create_timer(t - waited).timeout
		waited = t
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shots/shot_%d.png" % int(t))
		print("saved shots/shot_%d.png" % int(t))
	get_tree().quit()
