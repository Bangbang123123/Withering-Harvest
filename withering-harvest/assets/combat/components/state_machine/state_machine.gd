class_name StateMachine extends Node

@export var initial_state:State
var current_state:State
var states:Dictionary[StringName,State] = {}
signal state_changed(name)

@export var animation:AnimationPlayer

func _ready() -> void:
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.state_machine = self
	
	if initial_state:
		change_state(initial_state.name.to_lower())
	else:
		assert(false,"No initial state declared")
func _process(delta: float) -> void:
	current_state.update(delta)
func _input(event: InputEvent) -> void:
	current_state.handle_input(event)
func change_state(state_name:StringName) -> void:
	state_name = state_name.to_lower()
	
	# Stop current state
	if current_state:
		current_state.exit()
	var current_animation:StringName = animation.current_animation
	animation.stop()
	animation.animation_finished.emit(current_animation)
	
	# Start new state
	current_state = states.get(state_name)
	if current_state:
		current_state.enter()
		animation.play(state_name)
	else:
		assert(false,"Invalid ["+ state_name +"] state")
	
	state_changed.emit(current_state.name.to_lower())
func test_state(state_name:StringName) -> bool:
	return current_state.name.to_lower() == state_name.to_lower()
