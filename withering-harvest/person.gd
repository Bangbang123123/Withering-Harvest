extends CharacterBody2D

const SPEED = 300.0
@export var interact_box: Area2D

func _process(delta: float) -> void:

	# Movement
	var direction := Input.get_vector("left", "right", "up", "down")
	if direction != Vector2(0, 0):
		velocity = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED*0.1)
		velocity.y = move_toward(velocity.y, 0, SPEED*0.1)
	
	move_and_slide()
	
	# Interact
	if (Input.is_action_just_pressed("interact")):
		var target_body: Node2D = get_closest_body()
		
		if (target_body is Interactible):
			target_body.interact()

func get_closest_body() -> Node2D:
	
	var bodies:Array[Area2D] = interact_box.get_overlapping_areas()
	var closest_body:Node2D = null
	var distance: float = 0
	var lowest_distance: float = INF
	
	if (bodies.size() != 0):
		for body in bodies:
			
			if (body == self):
				continue
				
			if (body is Interactible):
				if (!body.is_interactible()):
					continue
			
				distance = body.global_position.distance_squared_to(self.global_position)
				
				if (lowest_distance > distance):
					closest_body = body
					lowest_distance = distance
	
	return closest_body;
