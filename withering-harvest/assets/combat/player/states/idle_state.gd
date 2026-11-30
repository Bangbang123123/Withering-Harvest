class_name IdleState extends State

func enter() -> void: pass
func exit() -> void: pass
func update(_delta:float) -> void: pass
func handle_input(event:InputEvent) -> void:
	if event.is_action_pressed(&"defense", false):
		state_machine.change_state(&"defense")
	elif event.is_action_pressed(&"dash"):
		state_machine.change_state(&"dash")
	elif event.is_action_pressed(&"attack"):
		state_machine.change_state(&"attack")
	else:
		var input_vector:Vector2 = Input.get_vector(&"left", &"right", &"up", &"down")

		if input_vector != Vector2.ZERO:
			state_machine.change_state(&"move")
	
