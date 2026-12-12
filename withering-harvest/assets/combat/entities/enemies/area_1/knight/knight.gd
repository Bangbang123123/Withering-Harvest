class_name Enemy extends CharacterBody2D

@export var target:Node2D
@export var animation_player:AnimationPlayer
@export var attack_1_projectile:PackedScene
@export var attack_cooldown:Timer
@export var battle_stats:BattleStats

@export var loot_table: Array[Dictionary] = [
	{ "name": &"SoulCrystal", "chance": 0.9, "min": 2, "max": 4 },
	{ "name": &"EverbloomSeeds", "chance": 0.2, "min": 1, "max": 2 },
]

var target_direction:Vector2
var target_distance:float
var direction:Vector2
var in_attack:bool = false
var is_dead:bool = false
signal died

func _ready() -> void:
	# TEMPORARY
	$ProgressBar.max_value = battle_stats.max_health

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
	var attack:Projectile = attack_1_projectile.instantiate()
	attack.global_position = global_position
	attack.damage *= battle_stats.attack_base
	velocity = direction * battle_stats.move_speed * 7
	
	attack.source = self
	get_tree().current_scene.add_child(attack)
	attack.direction = direction
	attack.speed = battle_stats.move_speed * 7
	
	await get_tree().create_timer(0.2).timeout
	velocity = Vector2.ZERO

# Health
func hit(damage:float) -> void:
	battle_stats.health -= damage
func death() -> void:
	if is_dead: return
	is_dead = true
	set_physics_process(false)
	set_process(false)
	$ProgressBar.visible = false
	
	animation_player.play(&"death")
	await animation_player.animation_finished
	
	died.emit()
	queue_free()
