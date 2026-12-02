class_name AxeWeapon extends ChargeComboWeapon

@export var slash1:PackedScene
@export var slash2:PackedScene
@export var charged:PackedScene
@export var battle_stats:BattleStats

@export var max_stacks: float = 10.0
var combo_stacks: float = 0.0
var decay_timer: float = 0.0
var in_rage:bool = false

func _process(delta: float) -> void:
	if in_rage:
		decay_timer -= delta
		if decay_timer <= 0:
			in_rage = false
			combo_stacks = 0.0
	else:
		decay_timer = max(0.0, decay_timer - delta)
		if decay_timer <= 0:
			combo_stacks = max(0.0, combo_stacks - delta)

func normal_attack(combo:int) -> void:
	# Combo stacks
	var total_damage:float = battle_stats.attack_base
	var speed:float = battle_stats.attack_speed
	if in_rage:
		total_damage *= 1.0 + (combo_stacks * 0.01)
		speed *= 1.0 + (combo_stacks * 0.02)
	
	# Combo attacks
	match combo:
		0: spawn_attack(slash1,total_damage,speed)
		1: spawn_attack(slash2,total_damage,speed)

func charged_attack() -> void:
	spawn_attack(charged,battle_stats.attack_base * 2.0,1.0)
	in_rage = true
	decay_timer = 10.0

func attack_hit() -> void:
	if !in_rage:
		var player_hp_percent:float = battle_stats.health/battle_stats.max_health
		decay_timer = 3.0
		var stack_gain:float = (1 - player_hp_percent) * (1 - player_hp_percent) * 0.5 + 1.0
		combo_stacks = min(combo_stacks + stack_gain, max_stacks)

func spawn_attack(atk_scene:PackedScene,total_damage:float,speed:float) -> void:
	var atk:AttackInstance = atk_scene.instantiate()
	
	atk.speed = speed
	atk.damage = total_damage
	atk.global_position = global_position
	atk.attack_finished.connect(attack_stopped)
	atk.rotation = rotation
	atk.attack_hit.connect(attack_hit)
	
	get_tree().current_scene.add_child(atk)
