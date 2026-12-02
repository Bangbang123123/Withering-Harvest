class_name IdleHotbarState extends State

func enter() -> void: pass
func exit() -> void: pass
func update(_delta:float) -> void: pass
func handle_input(event:InputEvent) -> void:
	if event.is_action_pressed(&"attack", false):
		state_machine.change_state(&"weapon")
	elif event.is_action_pressed(&"artifact"):
		state_machine.change_state(&"artifact")
