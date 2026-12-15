extends Enemy

@export var projectile_scene: PackedScene
@export var attack_cooldown: Timer
@export var preferred_range: float = 350.0
@export var cooldown_duration: float = 1.2

var target_direction: Vector2
var target_distance: float

func _ready() -> void:
	# TEMPORARY
	$ProgressBar.max_value = battle_stats.max_health
	loot_table = [
		{ "name": &"SoulCrystal", "chance": 0.9, "min": 2, "max": 4 },
		{ "name": &"EmberbloomSeeds", "chance": 0.2, "min": 1, "max": 2 },
	]

func _process(_delta: float) -> void:
	# TEMPORARY
	$ProgressBar.value = battle_stats.health
	if battle_stats.health <= 0:
		death()
	elif target:
		target_direction = (target.global_position - global_position).normalized()
		if !in_attack:
			target_distance = (target.global_position - global_position).length()
			
			if target_distance > preferred_range:
				velocity = target_direction * battle_stats.move_speed
				if !animation_player.is_playing():
					animation_player.play(&"idle")
			else:
				velocity = Vector2.ZERO
				if attack_cooldown.is_stopped():
					start_ranged_attack()
					in_attack = true
		move_and_slide()

func start_ranged_attack() -> void:
	target_direction = (target.global_position - global_position).normalized()
	
	animation_player.play(&"attack_1")
	await animation_player.animation_finished
	
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.MagicProjectile)
	
	attack_cooldown.start(cooldown_duration)
	in_attack = false

func spawn_projectiles() -> void:
	spawn_bullet(PI * 0.2)
	spawn_bullet(0.0)
	spawn_bullet(-PI * 0.2)

func spawn_bullet(angle:float) -> void:
	if !projectile_scene: return
	
	var aim_direction := (target.global_position - global_position).normalized()
	var projectile: Projectile = projectile_scene.instantiate()
	
	projectile.global_position = global_position
	projectile.direction = aim_direction.rotated(angle)
	projectile.speed = 450
	projectile.source = self
	projectile.life_time = 5
	projectile.damage *= battle_stats.attack_base
	
	get_parent().add_child(projectile)
	
