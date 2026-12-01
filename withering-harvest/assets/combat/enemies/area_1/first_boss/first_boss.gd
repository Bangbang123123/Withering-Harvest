class_name FirstBoss extends CharacterBody2D

@export var target:Node2D
@export var animation_player:AnimationPlayer
@export var attack_1_projectile:PackedScene
@export var attack_2_projectile:PackedScene
@export var attack_3_projectile:PackedScene
@export var attack_cooldown:Timer
@export var battle_stats:BattleStats

var target_direction:Vector2
var target_distance:float
var direction:Vector2
var in_attack:bool = false
var is_dead:bool = false

# Sounds
@export var audio:AudioComponent
@export var death_sound:AudioStream = preload("res://assets/combat/components/sound/sfx_crystal_boss_spawn.mp3")
@export var attack_1_sound:AudioStream = preload("res://assets/combat/components/sound/sfx_golem_boss_ground_punch.mp3")

func _ready() -> void:
	# TEMPORARY
	$ProgressBar.max_value = battle_stats.max_health

func _process(_delta: float) -> void:
	# TEMPORARY
	$ProgressBar.value = battle_stats.health
	if battle_stats.health <= 0:
		death()
	else:
		direction = (target.global_position - global_position).normalized()
		if !in_attack:
			target_distance = (target.global_position - global_position).length()
			velocity = direction * battle_stats.move_speed
			$Sprite2D.flip_h = sign(direction.x) < 0
			
			if target_distance >= 200:
				move_and_slide()
				if !animation_player.is_playing():
					animation_player.play(&"idle")
			elif animation_player.is_playing():
				animation_player.stop()
			
			if attack_cooldown.is_stopped():
				if  target_distance < 400:
					in_attack = true
					if randf() < 0.5:
						attack_1()
					else:
						attack_3()
				elif target_distance > 600:
					in_attack = true
					attack_2()

# Attacks
func attack_1() -> void:
	animation_player.play(&"attack_1")
	await animation_player.animation_finished
	attack_cooldown.start(2.0)
	in_attack = false
func play_attack_1_sound() -> void: audio.play_sound(attack_1_sound)


func attack_1_action() -> void:
	var attack:Projectile = attack_1_projectile.instantiate()
	attack.global_position = global_position
	attack.damage *= battle_stats.attack_base
	
	attack.source = self
	get_tree().current_scene.add_child(attack)
func attack_2() -> void:
	if await change_animation(&"attack_2"):
		attack_cooldown.start(0.5 / battle_stats.attack_speed)
	in_attack = false
func attack_2_action() -> void:
	target_direction = (target.global_position - global_position).normalized()
	var tang_direction:Vector2 = Vector2(-target_direction.y, target_direction.x)
	
	var end_point:Vector2 = (6.0 * target.global_position - global_position) * 0.2
	
	if end_point.length() < 1000:
		end_point = end_point.normalized() * 1000
	
	var distance:float = (end_point - global_position).length()/2.0
	
	
	var control_point:Vector2 = (global_position + end_point) * 0.5 + (tang_direction * distance)
	spawn_curved_projectile(control_point,end_point)
	control_point = (global_position + end_point) * 0.5
	spawn_curved_projectile(control_point,end_point)
	control_point = (global_position + end_point) * 0.5 - (tang_direction * distance)
	spawn_curved_projectile(control_point,end_point)
func spawn_curved_projectile(control_point:Vector2,end_point:Vector2) -> void:
	var attack:CurvedProjectile = attack_2_projectile.instantiate()
	attack.global_position = global_position
	attack.start_pos = global_position
	attack.control_point = control_point
	attack.target_pos = end_point
	attack.speed = 800 / (end_point - global_position).length()
	attack.source = self
	attack.damage *= battle_stats.attack_base
	
	get_tree().current_scene.add_child(attack)
func attack_3() -> void:
	if await change_animation(&"attack_3_first") and await change_animation(&"attack_3_second"):
		attack_cooldown.start(1.0 / battle_stats.attack_speed)
	
	in_attack = false
func attack_3_action() -> void:
	target_direction = (target.global_position - global_position).normalized()
	var attack:Projectile = attack_3_projectile.instantiate()
	attack.global_position = global_position
	attack.direction = target_direction
	attack.rotation = target_direction.angle()
	attack.source = self
	attack.damage *= battle_stats.attack_base
	
	get_tree().current_scene.add_child(attack)

func change_animation(anim_name:StringName) -> bool:
	if !is_dead: 
		animation_player.play(anim_name)
		await animation_player.animation_finished
		return animation_player.current_animation == anim_name
	return false
	
	# MAKE A SIGNAL THAT IS CHANGED BY ATTACK COMMANDS AND DEATH COMMANDS (AWAIT ANIM_END) AND CHECK IF LAST ANIMATION IS DEATH OR OTHER ONE

# Health
func hit(damage:float) -> void:
	battle_stats.health -= damage
func death() -> void:
	if !is_dead:
		is_dead = true
		$ProgressBar.visible = false
		
		animation_player.play(&"death")
		await get_tree().create_timer(1.0).timeout
		audio.play_sound(death_sound)
		await animation_player.animation_finished
