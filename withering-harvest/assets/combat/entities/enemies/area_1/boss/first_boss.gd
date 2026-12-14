class_name OvergrowthGolem extends Enemy

@export var simple_projectile:PackedScene

# Attack related
var target_distance:float
var direction:Vector2

@export var jump_velocity: float = -450.0
@export var jump_gravity: float = 1200.0
var is_jumping: bool = false
var vertical_velocity: float = 0.0
var jump_destination: Vector2
var initial_sprite_y: float = 0.0

# Attack cycle
@export var close_range_threshold := 300.0
var close_pattern: Array[String] = [
	"small_melee",
	"simple_shoot_spam",
	"circle_shoot",
	"small_melee",
	"simple_shoot_spam",
]
var far_pattern: Array[String] = [
	"jump_attack",
	"laser_beam",
	"circle_shoot",
	"jump_attack",
	"laser_beam",
]
var cycle_index := 0
var last_was_close := true

func _ready() -> void:
	$ProgressBar.max_value = battle_stats.max_health
func _process(delta: float) -> void:
	if target:
		$ProgressBar.value = battle_stats.health
		$Sprite2D.flip_h = sign((target.global_position - global_position).x) < 0
		
		if battle_stats.health <= 0:
			death()
		else:
			if !in_attack: execute_next_attack(target.global_position.distance_to(global_position))
			elif is_jumping: _process_jump(delta)


func execute_next_attack(player_distance: float) -> void:
	var is_close := player_distance <= close_range_threshold
	
	#if is_close != last_was_close:
	#	cycle_index = 0
	#	last_was_close = is_close
	
	var active_array: Array[String] = close_pattern if is_close else far_pattern
	var attack_name: String = active_array[cycle_index]
	
	cycle_index = (cycle_index + 1) % active_array.size()
	
	in_attack = true
	match attack_name:
		"small_melee": small_melee()
		"simple_shoot_spam": simple_shoot_spam()
		"jump_attack": jump_attack()
		"laser_beam": laser_beam()
		"circle_shoot": circle_shoot()

# --- Attack Functions ---

# Small Melee
func small_melee() -> void:
	animation_player.play(&"small_melee")
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	in_attack = false
func melee_action() -> void:
	var bodies:Array[Node2D] = $Hurtbox.get_overlapping_bodies()
	
	for body in bodies:
		if body is Player:
			body.direct_hit(battle_stats.attack_base)

# Simple shoot spam
func simple_shoot_spam() -> void:
	animation_player.play(&"simple_shoot_spam")
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	animation_player.play(&"simple_shoot_spam_loop")
	
	for i in range(7):
		if i % 2 == 0:
			spawn_bullet(PI * 0.2)
			spawn_bullet(0.0)
			spawn_bullet(-PI * 0.2)
		else:
			spawn_bullet(PI * 0.1)
			spawn_bullet(-PI * 0.1)
		await get_tree().create_timer(0.4).timeout
		if battle_stats.health <= 0 or !is_inside_tree(): return
	
	animation_player.stop()
	in_attack = false
func spawn_bullet(angle:float) -> void:
	if !simple_projectile: return
	
	var aim_direction := (target.global_position - global_position).normalized()
	var projectile: NormalBullet = simple_projectile.instantiate()
	
	projectile.global_position = global_position
	projectile.direction = aim_direction.rotated(angle)
	projectile.speed = 450
	projectile.source = self
	projectile.life_time = 5
	projectile.damage *= battle_stats.attack_base
	
	get_parent().add_child(projectile)

# Jump
func jump_attack() -> void:
	in_attack = true
	
	animation_player.play(&"jump")
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	
	jump_destination = target.global_position
	var jump_dir := (jump_destination - global_position).normalized()
	$Sprite2D.flip_h = sign(jump_dir.x) < 0
	
	var air_time:float = (2.0 * absf(jump_velocity)) / jump_gravity
	var distance_to_target := global_position.distance_to(jump_destination)
	
	velocity = jump_dir * (distance_to_target / air_time)
	vertical_velocity = jump_velocity
	is_jumping = true
func _process_jump(delta: float) -> void:
	vertical_velocity += jump_gravity * delta
	$Sprite2D.position.y += vertical_velocity * delta
	
	if $Sprite2D.position.y >= initial_sprite_y:
		$Sprite2D.position.y = initial_sprite_y
		vertical_velocity = 0.0
		is_jumping = false
		velocity = Vector2.ZERO
		_on_landed()
	move_and_slide()
func _on_landed() -> void:
	animation_player.play(&"land")
	
	var bodies:Array[Node2D] = $Hurtbox.get_overlapping_bodies()
	
	for body in bodies:
		if body is Player:
			body.direct_hit(battle_stats.attack_base)
	
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	in_attack = false

func laser_beam() -> void:
	in_attack = false

# Circle shoot
var n_bullets:int = 32
func circle_shoot() -> void:
	animation_player.play(&"simple_shoot_spam")
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	animation_player.play(&"simple_shoot_spam_loop")
	
	for i in range(24):
		var random_angle:float = randf_range(0,2*PI)
		for j in range(n_bullets):
			spawn_bullet(random_angle + 2*j*PI/n_bullets)
		await get_tree().create_timer(0.4).timeout
		if battle_stats.health <= 0 or !is_inside_tree(): return
	
	animation_player.stop()
	await get_tree().create_timer(5).timeout
	if battle_stats.health <= 0 or !is_inside_tree(): return
	in_attack = false
