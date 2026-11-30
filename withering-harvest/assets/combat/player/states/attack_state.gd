class_name AttackState extends State

@onready var player:Player = state_machine.get_parent()

func enter() -> void: pass
func exit() -> void: pass
func update(delta:float) -> void:
	var moving_vector:Vector2 = Input.get_vector(&"left", &"right", &"up", &"down")
	
	if moving_vector != Vector2.ZERO:
		player.direction = moving_vector
		player.current_speed = move_toward(player.velocity.length(), player.battle_stats.move_speed, player.acceleration * delta)
		player.velocity = player.direction * player.current_speed
	else:
		state_machine.change_state(&"idle")
func handle_input(event:InputEvent) -> void:
	if event.is_action_pressed(&"defense"):
		state_machine.change_state(&"defense")
	elif event.is_action_pressed(&"dash"):
		state_machine.change_state(&"dash")
	elif event.is_action_just_pressed(&"attack"):
		state_machine.change_state(&"attack")
