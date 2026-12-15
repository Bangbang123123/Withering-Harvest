class_name OvergrowthGolem extends Enemy

@export var melee:PackedScene
@export var simple_projectile:PackedScene
@export var laser:PackedScene
@export var mine_scene: PackedScene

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
@export var close_range_threshold := 200.0
var close_pattern: Array[String] = [
	"small_melee",
	"simple_shoot_spam",
	"circle_shoot",
	"small_melee",
	"simple_shoot_spam",
]
var far_pattern: Array[String] = [
	"small_melee",
	"jump_attack",
	"laser_beam",
	"circle_shoot",
	"simple_shoot_spam",
]
var cycle_index := 0
var is_phase_2:bool = true

func _exit_tree() -> void:
	print("[Boss] saiu da árvore em ", Time.get_ticks_msec())

func _ready() -> void:
	$ProgressBar.max_value = battle_stats.max_health
	died.connect(_on_boss_died)

func _process(delta: float) -> void:
	if target:
		$ProgressBar.value = battle_stats.health
		$Sprite2D.flip_h = sign((target.global_position - global_position).x) < 0
		is_phase_2 = 2 * battle_stats.health <= battle_stats.max_health
		
		if battle_stats.health <= 0:
			death()
		else:
			if !in_attack: execute_next_attack(target.global_position.distance_to(global_position))
			elif is_jumping: _process_jump(delta)
			move_and_slide()


func execute_next_attack(player_distance: float) -> void:
	var is_close := player_distance <= close_range_threshold
	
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
	if is_phase_2:
		animation_player.play(&"dash_melee")
		await animation_player.animation_finished
		velocity = Vector2.ZERO
		if battle_stats.health <= 0 or !is_inside_tree(): return
		animation_player.play(&"idle")
		await get_tree().create_timer(1).timeout
	else:
		animation_player.play(&"small_melee")
		await animation_player.animation_finished
		if battle_stats.health <= 0 or !is_inside_tree(): return
		animation_player.play(&"idle")
		await get_tree().create_timer(1.5).timeout
	in_attack = false
func start_dash() -> void:
	velocity = (target.global_position - global_position).normalized() * battle_stats.move_speed * 7
func dash_melee_action() -> void:
	var attack:AnimatedProjectile = melee.instantiate()
	attack.damage = battle_stats.attack_base * 2
	
	attack.source = self
	attack.speed = 0.0
	attack.global_position = global_position
	get_parent().add_child(attack)
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Explosion)
	attack.activate()
func melee_action() -> void:
	var attack:AnimatedProjectile = melee.instantiate()
	attack.damage = battle_stats.attack_base * 2
	
	attack.source = self
	attack.speed = 0.0
	
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Explosion)
	add_child(attack)
	
	velocity = Vector2.ZERO

# Simple shoot spam
func simple_shoot_spam() -> void:
	animation_player.play(&"simple_shoot_spam")
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.GolemBossBeam)
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	animation_player.play(&"simple_shoot_spam_loop")
	
	if is_phase_2:
		var start_angle:float = (target.global_position - global_position).angle()
		spawn_laser_beam(start_angle + PI * 0.5)
		spawn_laser_beam(start_angle - PI * 0.5)
	
	for i in range(7):
		if i % 2 == 0:
			spawn_bullet(PI * 0.2)
			spawn_bullet(0.0)
			spawn_bullet(-PI * 0.2)
			spawn_bullet(0.2)
			spawn_bullet(-PI * 0.1)
		else:
			spawn_bullet(PI * 0.1)
			spawn_bullet(-PI * 0.1)
			spawn_bullet(0.2)
			spawn_bullet(-PI * 0.1)
			
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.MagicProjectile)
		await get_tree().create_timer(0.4).timeout
		if battle_stats.health <= 0 or !is_inside_tree(): return
	
	animation_player.stop()
	animation_player.play(&"idle")
	await get_tree().create_timer(2).timeout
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
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Dash)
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
func _on_landed() -> void:
	animation_player.play(&"land")
	
	if is_phase_2:
		melee_action()
		for j in range(8):
			spawn_bullet(2*j*PI/8)
			
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.MagicProjectile)
	else:
		melee_action()
	
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	animation_player.play(&"idle")
	await get_tree().create_timer(1.0).timeout
	in_attack = false

# Laser
func laser_beam() -> void:
	if !laser or !target:
		in_attack = false
		return
	var start_angle:float = (target.global_position - global_position).angle()
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.GolemBossBeam)
	animation_player.play(&"simple_shoot_spam")
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	animation_player.play(&"simple_shoot_spam_loop")
	
	spawn_laser_beam(start_angle)
	if is_phase_2:
		# time 2.5 / quantity
		var rdm_quantity: int = randi_range(13, 22)
		
		for i in range(rdm_quantity):
			var random_angle:float = randf_range(0,2*PI)
			var random_distance:float = randf_range(0,300)
			var spawn_position := target.global_position + Vector2(0,1).rotated(random_angle) * random_distance
			_spawn_mine(spawn_position)
			await get_tree().create_timer(2.5/rdm_quantity).timeout
	if battle_stats.health <= 0 or !is_inside_tree(): return
	animation_player.play(&"idle")
	await get_tree().create_timer(2.0).timeout
	in_attack = false
func spawn_laser_beam(start_angle:float,duration:float = 2.5) -> LaserBeam:
	var new_laser:LaserBeam = laser.instantiate()
	new_laser.global_position = global_position
	new_laser.target_node = target
	new_laser.rotation = start_angle
	new_laser.source_node = self
	new_laser.duration = duration
	new_laser.damage = battle_stats.attack_base * 0.1
	get_parent().add_child(new_laser)
	return new_laser

# Circle shoot
var n_bullets:int = 32
func circle_shoot() -> void:
	animation_player.play(&"simple_shoot_spam")
	await animation_player.animation_finished
	if battle_stats.health <= 0 or !is_inside_tree(): return
	animation_player.play(&"simple_shoot_spam_loop")
	
	for i in range(12):
		var random_angle:float = randf_range(0,2*PI)
		for j in range(n_bullets):
			spawn_bullet(random_angle + 2*j*PI/n_bullets)
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.MagicProjectile)
		await get_tree().create_timer(0.4).timeout
		if battle_stats.health <= 0 or !is_inside_tree(): return
	
	animation_player.stop()
	animation_player.play(&"idle")
	await get_tree().create_timer(3.0).timeout
	if battle_stats.health <= 0 or !is_inside_tree(): return
	in_attack = false

func _on_boss_died() -> void:
	GlobalAudioComponent.musics.set_scene(GlobalAudioComponent.musics.SceneEnum.Credits)
	(get_tree().current_scene as World).play_credits(self)

func death() -> void:
	if is_dead: return
	is_dead = true
	set_physics_process(false)
	set_process(false)
	$ProgressBar.visible = false
	
	animation_player.play(&"death")
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.GolemBossDeath)
	await animation_player.animation_finished
	
	if death_linger > 0.0:
		await get_tree().create_timer(death_linger).timeout
	
	died.emit()
	queue_free()

func _spawn_mine(spawn_position: Vector2) -> void:
	var mine: Projectile = mine_scene.instantiate()
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.WormEnemyDropingExplosiveFruit)
	mine.global_position = spawn_position
	mine.speed = 0.0
	mine.source = self
	mine.damage *= battle_stats.attack_base
	get_parent().add_child(mine)
	await get_tree().create_timer(1.2).timeout
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Explosion)
