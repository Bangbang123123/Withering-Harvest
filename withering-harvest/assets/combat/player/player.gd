class_name Player extends CharacterBody2D

# Connections
enum INPUT_STATES {IDLE, MOVING, DASH, CHARGING, ATTACK, PARRY, DEFENSE}
@export var interact_box: Area2D
@export var dash_timer:Timer
@export var dash_duration:Timer
@export var defense_cooldown:Timer
@export var animation_player:AnimationPlayer
@export var combo_component:ComboComponent
@export var player_attack:PlayerAttack

# Movement
var current_speed:float = 0
var direction:Vector2 = Vector2(0,0)
var motion:Vector2 = Vector2.ZERO
const acceleration:float = 2000
const friction:float = 2000
const dash_multiplier:float = 7

# Sounds
@export var audio:AudioComponent
@export var death_sound:AudioStream = preload("res://assets/combat/components/sound/sfx_player_death.mp3")
@export var parry_sound:AudioStream = preload("res://assets/combat/components/sound/sfx_player_parry.mp3")
@export var attack_sound:AudioStream = preload("res://assets/combat/components/sound/sfx_player_normal_attack.mp3")


# Stats
var current_state:int = INPUT_STATES.IDLE
@export var battle_stats:BattleStats

# TEMPORARY
var is_dead:bool = false
func _ready() -> void:
	$ProgressBar.max_value = battle_stats.max_health

func _physics_process(delta: float) -> void:
	if !is_dead:
		# Movement
		apply_state(delta)
		
		# Interact
		if (Input.is_action_just_pressed("interact")):
			var target:Interactible = get_interactible()
			if target != null: target.interact()
		
		# TEMPORARY
		player_attack.rotation = direction.angle()
		$ProgressBar.value = battle_stats.health
		$Sprite2D.flip_h = direction.x < 0
		
		if battle_stats.health <= 0:
			death()

# State machine
func test_attack() -> bool:
	if Input.is_action_just_pressed("attack"):
		current_state = INPUT_STATES.ATTACK
		combo_component.attack_pressed()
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
						current_speed = move_toward(velocity.length(), battle_stats.move_speed, acceleration * delta)
						velocity = direction * current_speed
						test_dash()
					else:
						animation_player.play(&"idle")
						current_state = INPUT_STATES.IDLE
		INPUT_STATES.DASH:
			velocity = direction * battle_stats.move_speed * dash_multiplier
			
			if dash_duration.is_stopped():
				animation_player.play(&"idle")
				current_state = INPUT_STATES.IDLE
				velocity = direction * battle_stats.move_speed
		INPUT_STATES.ATTACK:
			if !test_dash() and Input.is_action_just_pressed("attack"):
				combo_component.attack_pressed()
		INPUT_STATES.DEFENSE,INPUT_STATES.PARRY:
			test_dash()
	
	# Movement
	if current_state != INPUT_STATES.MOVING and current_state != INPUT_STATES.DASH:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	motion = velocity
	move_and_slide()

# Attack and defense
func hit(source:Projectile) -> void:
	if !is_dead:
		if current_state == INPUT_STATES.DEFENSE:
			current_state = INPUT_STATES.PARRY
			velocity = (global_position - source.position).normalized() * 100
			defense_cooldown.stop()
			animation_player.play(&"parry")
			audio.play_sound(parry_sound)
			source.hit()
		elif current_state != INPUT_STATES.DASH:
			battle_stats.health -= source.damage
			source.hit()
func death() -> void:
	if !is_dead:
		is_dead = true
		$ProgressBar.visible = false
		audio.play_sound(death_sound)
		animation_player.play(&"death")

func update_attack(combo:ComboStep) -> void:
	audio.play_sound(attack_sound)
	player_attack.reset(combo)
func attack_ended() -> void:
	combo_component.attack_ended()
func get_attack_speed() -> float:
	return battle_stats.attack_speed
func get_attack_damage() -> float:
	return battle_stats.attack_base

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
	if !animation_player.is_playing() and !is_dead:
		animation_player.play(&"idle")
		current_state = INPUT_STATES.IDLE
