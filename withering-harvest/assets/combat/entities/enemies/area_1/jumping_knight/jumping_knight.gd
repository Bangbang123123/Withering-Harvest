extends Enemy

@export var attack_cooldown: Timer
@export var attack_range: float = 200.0
@export var cooldown_duration: float = 1.5

@export var jump_velocity: float = -450.0
@export var jump_gravity: float = 1200.0

var target_direction: Vector2
var target_distance: float

# Jump state variables
var is_jumping: bool = false
var vertical_velocity: float = 0.0
var jump_destination: Vector2
var initial_sprite_y: float = 0.0

func _ready() -> void:
	# Save the sprite's resting local Y position so it returns accurately
	initial_sprite_y = $Sprite2D.position.y
	
	# TEMPORARY
	$ProgressBar.max_value = battle_stats.max_health
	loot_table = [
		{ "name": &"SoulCrystal", "chance": 0.4, "min": 1, "max": 2 },
		{ "name": &"EmberbloomSeeds", "chance": 0.1, "min": 1, "max": 1 },
		{ "name": &"EverbloomSeeds", "chance": 0.1, "min": 1, "max": 1 },
	]

func _physics_process(delta: float) -> void:
	# TEMPORARY
	$ProgressBar.value = battle_stats.health
	if battle_stats.health <= 0:
		death()
		return
	
	if is_jumping:
		_process_jump(delta)
	elif target:
		target_direction = (target.global_position - global_position).normalized()
		if !in_attack:
			target_distance = (target.global_position - global_position).length()
			$Sprite2D.flip_h = sign(target_direction.x) < 0
			
			if target_distance > attack_range:
				velocity = target_direction * battle_stats.move_speed
				if !animation_player.is_playing():
					animation_player.play(&"idle")
			else:
				velocity = Vector2.ZERO
				if attack_cooldown.is_stopped():
					_start_jump_attack()

	move_and_slide()

func _start_jump_attack() -> void:
	in_attack = true
	
	animation_player.play(&"jump")
	await animation_player.animation_finished
	
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Dash)
	
	# Lock onto the player's last known position at the moment of the jump
	jump_destination = target.global_position
	var jump_dir := (jump_destination - global_position).normalized()
	$Sprite2D.flip_h = sign(jump_dir.x) < 0
	
	var air_time := (2.0 * absf(jump_velocity)) / jump_gravity
	var distance_to_target := global_position.distance_to(jump_destination)
	
	# Set ground velocity so the enemy lands right at jump_destination when air_time ends
	velocity = jump_dir * (distance_to_target / air_time)
	vertical_velocity = jump_velocity
	is_jumping = true

func _process_jump(delta: float) -> void:
	# Apply simulated vertical velocity and gravity to Sprite2D
	vertical_velocity += jump_gravity * delta
	$Sprite2D.position.y += vertical_velocity * delta

	# Check if the sprite has returned to or passed its initial resting Y position
	if $Sprite2D.position.y >= initial_sprite_y:
		$Sprite2D.position.y = initial_sprite_y
		vertical_velocity = 0.0
		is_jumping = false
		velocity = Vector2.ZERO
		_on_landed()

func _on_landed() -> void:
	animation_player.play(&"land")
	
	attack_cooldown.start(cooldown_duration)
	var bodies:Array[Node2D] = $Hurtbox.get_overlapping_bodies()
	
	for body in bodies:
		if body is Player:
			body.direct_hit(battle_stats.attack_base)
	
	await get_tree().create_timer(1.0).timeout
	in_attack = false
