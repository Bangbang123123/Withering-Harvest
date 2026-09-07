class_name Player extends CharacterBody2D

# Constants
const SPEED = 300.0

# Connections
enum INPUT_STATES {IDLE, MOVING, DASH, CHARGING, ATTACK, PARRY, DEFENSE}
@export var interact_box: Area2D
@export var dash_timer:Timer
@export var dash_duration:Timer
var battle_stats:BattleStats = BattleStats.new()

# Globals
var direction: Vector2 = Vector2(0,0)
var current_state:int = INPUT_STATES.IDLE

func hit(source:Projectile) -> void:
	if source.source is Enemy:
		battle_stats.damage_action(source.damage)
		source.delete()

func _ready() -> void:
	$ProgressBar.max_value = battle_stats.max_health

func _process(_delta: float) -> void:
	# Movement
	test_state()
	
	# Interact
	if (Input.is_action_just_pressed("interact")):
		var target:Interactible = get_interactible()
		if target != null: target.interact()
	
	$ProgressBar.value = battle_stats.health

func test_state():
	var moving_vector:Vector2 = Input.get_vector("left","right","up","down")
	
	match current_state:
		INPUT_STATES.IDLE:
			if moving_vector != Vector2(0,0):
				# Capturing last direction
				direction = moving_vector
				
				# Change state
				current_state = INPUT_STATES.MOVING
		INPUT_STATES.MOVING:
			if moving_vector != Vector2(0,0):
				# Applying movement
				direction = moving_vector
				velocity = direction * SPEED
				
				# If dashing, change state
				if Input.is_action_just_pressed("dash") && dash_timer.is_stopped():
					current_state = INPUT_STATES.DASH
					dash_duration.start()
					dash_timer.start()
			else:
				# If movement stopped, change state
				current_state = INPUT_STATES.IDLE
				velocity = Vector2(0,0)
		INPUT_STATES.DASH:
			# Applying dashing speed without direction change
			velocity = direction * SPEED * 7
			
			# Changing state when dash stops
			if dash_duration.is_stopped():
				velocity = Vector2(0,0)
				current_state = INPUT_STATES.IDLE
	
	move_and_slide()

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
