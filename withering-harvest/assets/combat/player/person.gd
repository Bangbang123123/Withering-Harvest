class_name Player extends CharacterBody2D

# Connections
enum INPUT_STATES {IDLE, MOVING, DASH, CHARGING, ATTACK, PARRY, DEFENSE}
@export var interact_box: Area2D
@export var dash_timer:Timer
@export var dash_duration:Timer
@export var attack_cooldown:Timer
@export var defense_cooldown:Timer
@export var attack_projectile:PackedScene
@export var animation_player:AnimationPlayer

# Movement
var current_speed:float = 0
var speed:float = 500
var direction:Vector2 = Vector2(0,0)
var motion:Vector2 = Vector2.ZERO
var acceleration:float = 2000
var friction:float = 2000

# Stats
var current_state:int = INPUT_STATES.IDLE
var battle_stats:BattleStats = BattleStats.new()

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
	$Sprite2D.flip_h = direction.x < 0

func test_attack() -> bool:
	if Input.is_action_pressed("attack") and attack_cooldown.is_stopped():
		current_state = INPUT_STATES.ATTACK
		animation_player.play(&"attack")
		return true
	return false
func test_defense() -> bool:
	if Input.is_action_just_pressed("defense") and defense_cooldown.is_stopped():
		current_state = INPUT_STATES.DEFENSE
		defense_cooldown.start()
		animation_player.play(&"defense")
		return true
	return false
func test_moving(moving_vector:Vector2) -> bool:
	if moving_vector.length_squared() > 0:
		direction = moving_vector
		current_state = INPUT_STATES.MOVING
		animation_player.play(&"moving")
		return true
	return false
func test_dash() -> bool:
	if Input.is_action_just_pressed("dash") && dash_timer.is_stopped():
		current_state = INPUT_STATES.DASH
		dash_duration.start()
		dash_timer.start()
		animation_player.play(&"dash")
		return true
	return false

func apply_state(delta:float):
	var moving_vector:Vector2 = Input.get_vector("left","right","up","down")
	
	match current_state:
		INPUT_STATES.IDLE:
			if !test_attack():
				if !test_defense():
					test_moving(moving_vector)
		INPUT_STATES.MOVING:
			if !test_attack():
				if !test_defense():
					if moving_vector.length_squared() > 0:
						direction = moving_vector
						current_speed = move_toward(velocity.length(), speed, acceleration * delta)
						velocity = direction * current_speed
						test_dash()
					else:
						animation_player.play(&"idle")
						current_state = INPUT_STATES.IDLE
		INPUT_STATES.DASH:
			velocity = direction * speed * 7
			
			if dash_duration.is_stopped():
				animation_player.play(&"idle")
				current_state = INPUT_STATES.IDLE
				velocity = direction * speed
		INPUT_STATES.ATTACK,INPUT_STATES.DEFENSE,INPUT_STATES.PARRY:
			test_dash()
	
	# Movement
	if current_state != INPUT_STATES.MOVING and current_state != INPUT_STATES.DASH:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	motion = velocity
	move_and_slide()

func attack() -> void:
	var new_attack:PlayerAttack = attack_projectile.instantiate()
	new_attack.source = self
	new_attack.time = 0.25
	new_attack.rotation = direction.angle()
	new_attack.position = direction * 20
	add_child(new_attack)
	attack_cooldown.start()


func hit(source:Projectile) -> void:
	if current_state == INPUT_STATES.DEFENSE:
		current_state = INPUT_STATES.PARRY
		velocity = (global_position - source.position).normalized() * 100
		defense_cooldown.stop()
		animation_player.play(&"parry")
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


func _animation_finished(_anim_name: StringName) -> void:
	if !animation_player.is_playing():
		animation_player.play(&"idle")
		current_state = INPUT_STATES.IDLE
