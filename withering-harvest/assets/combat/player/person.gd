class_name Player extends CharacterBody2D

# Constants
const SPEED = 300.0

# Connections
enum INPUT_STATES {IDLE, MOVING, DASH, CHARGING, ATTACK, PARRY, DEFENSE}
@export var interact_box: Area2D
@export var dash_timer:Timer
@export var dash_duration:Timer
@export var attack_cooldown:Timer
@export var defense_cooldown:Timer
@export var attack_projectile:PackedScene

@export var animation:AnimationManager
var battle_stats:BattleStats = BattleStats.new()

# Globals
var direction: Vector2 = Vector2(0,0)
var current_state:int = INPUT_STATES.IDLE

# TEMPORARY
func _ready() -> void:
	$ProgressBar.max_value = battle_stats.max_health

func _process(delta: float) -> void:
	# Movement
	apply_state(delta)
	
	# Interact
	if (Input.is_action_just_pressed("interact")):
		var target:Interactible = get_interactible()
		if target != null: target.interact()
	
	# TEMPORARY
	$ProgressBar.value = battle_stats.health


func test_attack() -> bool:
	if Input.is_action_pressed("attack") and attack_cooldown.is_stopped():
		current_state = INPUT_STATES.ATTACK
		animation.run_animation(&"attack")
		return true
	return false
func test_defense() -> bool:
	if Input.is_action_pressed("defense") and defense_cooldown.is_stopped():
		current_state = INPUT_STATES.DEFENSE
		defense_cooldown.start()
		animation.run_animation(&"defense")
		return true
	return false
func test_moving(moving_vector:Vector2) -> bool:
	if moving_vector.length_squared() > 0:
		direction = moving_vector
		current_state = INPUT_STATES.MOVING
		animation.run_animation(&"move")
		return true
	return false

func apply_state(_delta:float):
	var moving_vector:Vector2 = Input.get_vector("left","right","up","down")
	
	match current_state:
		INPUT_STATES.IDLE:
			velocity = Vector2.ZERO
			if !test_attack():
				if !test_defense():
					test_moving(moving_vector)
		INPUT_STATES.MOVING:
			if !test_attack():
				if !test_defense():
					if moving_vector.length_squared() > 0:
						direction = moving_vector
						velocity = direction * SPEED
						
						if Input.is_action_just_pressed("dash") && dash_timer.is_stopped():
							current_state = INPUT_STATES.DASH
							dash_duration.start()
							dash_timer.start()
							animation.run_animation(&"dash")
					else:
						animation.run_animation(&"idle")
						current_state = INPUT_STATES.IDLE
						velocity = Vector2.ZERO
		INPUT_STATES.DASH:
			velocity = direction * SPEED * 7
			
			if dash_duration.is_stopped():
				velocity = Vector2.ZERO
				animation.run_animation(&"idle")
				current_state = INPUT_STATES.IDLE
		INPUT_STATES.ATTACK:
			velocity = Vector2.ZERO
			if !animation.running:
				animation.run_animation(&"idle")
				current_state = INPUT_STATES.IDLE
		INPUT_STATES.DEFENSE:
			velocity = Vector2.ZERO
			if !animation.running:
				animation.run_animation(&"idle")
				current_state = INPUT_STATES.IDLE
		INPUT_STATES.PARRY:
			if !animation.running:
				animation.run_animation(&"idle")
				current_state = INPUT_STATES.IDLE
	move_and_slide()

func attack() -> void:
	var new_attack:PlayerAttack = attack_projectile.instantiate()
	new_attack.source = self
	new_attack.time = 0.25
	new_attack.rotation = direction.angle()
	add_child(new_attack)
	attack_cooldown.start()


func hit(source:Projectile) -> void:
	if source.source is Enemy:
		if current_state == INPUT_STATES.DEFENSE:
			current_state = INPUT_STATES.PARRY
			velocity = (global_position - source.position).normalized() * 100
			defense_cooldown.stop()
			animation.run_animation(&"parry")
			source.delete()
		elif current_state != INPUT_STATES.DASH:
			battle_stats.damage_action(source.damage)
			source.delete()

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
