class_name SwordWeapon extends NormalComboWeapon

@export var slash1:PackedScene
@export var slash2:PackedScene
@export var player:Player

func normal_attack(combo:int) -> void:
	hotbar.item_action.emit()
	
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.NormalAttack)
	
	# Combo stacks
	var total_damage:float = player.battle_stats.attack_base
	var speed:float = player.battle_stats.attack_speed
	
	# Combo attacks
	match combo:
		0: spawn_attack(slash1,total_damage,speed)
		1: spawn_attack(slash2,total_damage,speed)

func spawn_attack(atk_scene:PackedScene,total_damage:float,speed:float) -> void:
	var atk:AttackInstance = atk_scene.instantiate()
	
	atk.speed = speed
	atk.damage = total_damage
	atk.attack_finished.connect(attack_stopped)
	stopped_use.connect(atk.cancel_attack)
	atk.rotation = player.direction.angle()
	atk.position = 30.0 * player.direction
	
	add_child(atk)
