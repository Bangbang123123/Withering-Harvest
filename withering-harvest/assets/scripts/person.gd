extends CharacterBody2D

# Constants
const SPEED = 300.0

# Connections
enum INPUT_STATES {IDLE, MOVING, DASH, CHARGING, ATTACK, PARRY, DEFENSE}
@export var interact_box: Area2D
@export var dash_timer:Timer
@export var dash_duration:Timer

# Globals
var direction: Vector2 = Vector2(0,0)
var current_state:int = INPUT_STATES.IDLE

func _process(_delta: float) -> void:
	# Movement
	test_state()
	velocity = direction * SPEED
	
	move_and_slide()
	
	# Interact
	if (Input.is_action_just_pressed("interact")):
		get_interactible().interact()


func test_state():
	var moving_vector:Vector2 = Input.get_vector("left","right","up","down")
	
	match current_state:
		INPUT_STATES.IDLE:
			if moving_vector != Vector2(0,0):
				current_state = INPUT_STATES.MOVING
				direction = moving_vector
			else:
				direction = Vector2(0,0)
		INPUT_STATES.MOVING:
			if moving_vector != Vector2(0,0):
				if Input.is_action_just_pressed("dash") && dash_timer.is_stopped():
					current_state = INPUT_STATES.DASH
					direction = moving_vector * 7
					dash_duration.start()
					dash_timer.start()
				else:
					current_state = INPUT_STATES.MOVING
					direction = moving_vector
			else:
				current_state = INPUT_STATES.IDLE
				direction = Vector2(0,0)
		INPUT_STATES.DASH:
			if dash_duration.is_stopped():
				current_state = INPUT_STATES.IDLE


func get_interactible() -> Interactible:
	var bodies:Array[Area2D] = interact_box.get_overlapping_areas()
	var closest_body:Interactible = null
	var distance: float = 0
	var lowest_distance: float = INF
	
	if (bodies.size() != 0):
		for body in bodies:
			if (body is Interactible && body != self):
				if (!body.is_interactible()):
					continue
				
				distance = body.global_position.distance_squared_to(self.global_position)
				
				if (lowest_distance > distance):
					closest_body = body
					lowest_distance = distance
	
	return closest_body;
