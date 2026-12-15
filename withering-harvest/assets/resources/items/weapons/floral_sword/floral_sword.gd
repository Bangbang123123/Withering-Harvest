class_name FloralWeapon extends NormalComboWeapon

@export var slash1:PackedScene
@export var slash2:PackedScene
@export var explosion:PackedScene
@export var player:Player
@export var defense_time:Timer

func normal_attack(combo:int) -> void:
	hotbar.item_action.emit()
	
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.FloralSword)
	
	# Combo stacks
	var total_damage:float = player.battle_stats.attack_base
	var speed:float = player.battle_stats.attack_speed
	
	# Combo attacks
	match combo:
		0: spawn_attack(slash1,total_damage,speed)
		1: spawn_attack(slash2,total_damage,speed)
	
	# Random event
	if randf() < 0.03:
		var action:int = randi_range(0,2)
		match action:
			0: player.battle_stats.health += player.battle_stats.max_health * 0.1
			1: spawn_explosion()
			2: activate_defense()

func activate_defense() -> void:
	defense_time.start()
	player.battle_stats.defense = 2.0
	player.battle_stats.shield += player.battle_stats.max_health * 0.2
func _on_timer_timeout() -> void:
	player.battle_stats.defense = 1.0

func spawn_explosion() -> void:
	var new_explosion:AttackInstance = explosion.instantiate()
	
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Explosion)
	new_explosion.damage = hotbar.player.battle_stats.attack_base * 0.1
	new_explosion.scale = Vector2(2.0,2.0)
	new_explosion.position = 30.0 * hotbar.player.direction
	add_child(new_explosion)

func spawn_attack(atk_scene:PackedScene,total_damage:float,speed:float) -> void:
	var atk:AttackInstance = atk_scene.instantiate()
	
	atk.speed = speed
	atk.damage = total_damage * 1.2
	atk.attack_finished.connect(attack_stopped)
	stopped_use.connect(atk.cancel_attack)
	atk.rotation = player.direction.angle()
	atk.position = 30.0 * player.direction
	
	add_child(atk)
