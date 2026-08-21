extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:
	# Handle jump.
	if Input.is_action_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_vector("left", "right", "up", "down")
	if direction != Vector2(0, 0):
		velocity = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED*0.1)
		velocity.y = move_toward(velocity.y, 0, SPEED*0.1)
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta * 3

	move_and_slide()
