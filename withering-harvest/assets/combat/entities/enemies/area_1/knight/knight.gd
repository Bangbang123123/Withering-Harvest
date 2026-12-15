extends Enemy

@export var attack_1_projectile:PackedScene
@export var attack_cooldown:Timer

var target_direction:Vector2
var target_distance:float
var direction:Vector2

func _ready() -> void:
	# TEMPORARY
	$ProgressBar.max_value = battle_stats.max_health
	loot_table = [
		{ "name": &"SoulCrystal", "chance": 0.4, "min": 1, "max": 2 },
		{ "name": &"EmberbloomSeeds", "chance": 0.1, "min": 1, "max": 1 },
		{ "name": &"EverbloomSeeds", "chance": 0.1, "min": 1, "max": 1 },
	]

func _process(_delta: float) -> void:
	# TEMPORARY
	$ProgressBar.value = battle_stats.health
	if battle_stats.health <= 0:
		death()
	elif target:
		direction = (target.global_position - global_position).normalized()
		if !in_attack:
			target_distance = (target.global_position - global_position).length()
			
			$Sprite2D.flip_h = sign(direction.x) < 0
			
			if target_distance >= 200:
				velocity = direction * battle_stats.move_speed
				if !animation_player.is_playing():
					animation_player.play(&"idle")
			else:
				velocity = Vector2.ZERO
				if attack_cooldown.is_stopped():
					attack_1()
					in_attack = true
		move_and_slide()

# Attacks
func attack_1() -> void:
	animation_player.play(&"dash_attack")
	await animation_player.animation_finished
	attack_cooldown.start(0.5)
	in_attack = false
func attack_1_action() -> void:
	var attack:AnimatedProjectile = attack_1_projectile.instantiate()
	attack.damage *= battle_stats.attack_base
	velocity = direction * battle_stats.move_speed * 7
	
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Dash)
	
	attack.source = self
	add_child(attack)
	attack.activate()
	
	await get_tree().create_timer(0.2).timeout
	velocity = Vector2.ZERO
