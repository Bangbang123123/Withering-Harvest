class_name DefenseState extends State

var defense_current_time:float = 0.0

func enter() -> void:
	defense_current_time = 0.0
func exit() -> void:
	defense_current_time = 0.0
func update(delta:float) -> void:
	defense_current_time += delta
func handle_input(event:InputEvent) -> void:
	if event.is_action_pressed(&"dash"):
		state_machine.change_state(&"dash")
	elif event.is_action_pressed(&"attack"):
		state_machine.change_state(&"attack")
	elif event.is_action_released(&"defense"):
		state_machine.change_state(&"idle")
