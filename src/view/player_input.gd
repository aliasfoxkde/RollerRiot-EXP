class_name PlayerInput


static func build_command() -> PlayerCommand:
	var cmd := PlayerCommand.new()
	var x := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var y := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	cmd.move = Vector2(-x, y).limit_length(1.0)
	cmd.boost = Input.is_action_pressed("boost")
	cmd.brake = Input.is_action_pressed("brake")
	cmd.do_push = Input.is_action_just_pressed("push")
	cmd.do_pass = Input.is_action_just_pressed("pass")
	cmd.do_evade = Input.is_action_just_pressed("evade")
	return cmd