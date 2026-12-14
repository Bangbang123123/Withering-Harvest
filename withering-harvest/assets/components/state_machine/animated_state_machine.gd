class_name AnimatedStateMachine extends StateMachine

@export var animation:AnimationPlayer

func change_state(state_name:StringName) -> void:
	state_name = state_name.to_lower()
	
	# Stop current state
	if state_name == &"dash" and !states[&"dash"].dash_cooldown.is_stopped(): return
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
