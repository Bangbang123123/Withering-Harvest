extends CharacterBody2D

const SPEED = 300.0

func _physics_process(delta: float) -> void:

	var direction := Input.get_vector("left", "right", "up", "down")
	if direction != Vector2(0, 0):
		velocity = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED*0.1)
		velocity.y = move_toward(velocity.y, 0, SPEED*0.1)
	

	move_and_slide()
