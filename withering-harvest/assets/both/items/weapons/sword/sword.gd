class_name SwordWeapon extends NormalComboWeapon

@export var slash1:PackedScene
@export var slash2:PackedScene
@export var battle_stats:BattleStats

func normal_attack(combo:int) -> void:
	# Combo stacks
	var total_damage:float = battle_stats.attack_base
	var speed:float = battle_stats.attack_speed
	
	# Combo attacks
	match combo:
		0: spawn_attack(slash1,total_damage,speed)
		1: spawn_attack(slash2,total_damage,speed)

func spawn_attack(atk_scene:PackedScene,total_damage:float,speed:float) -> void:
	var atk:AttackInstance = atk_scene.instantiate()
	
	atk.speed = speed
	atk.damage = total_damage
	atk.global_position = global_position
	atk.attack_finished.connect(attack_stopped)
	stop_attack.connect(atk.cancel_attack)
	atk.rotation = rotation
	
	get_tree().current_scene.add_child(atk)
