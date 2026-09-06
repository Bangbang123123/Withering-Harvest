class_name BattleStats extends Resource

# Health
signal health_changed(new_health: float)
signal max_health_changed(new_max_health: float)
@export var max_health: float:
	set(value):
		max_health = max(0.0, value)
		max_health_changed.emit(max_health)
		health = health
@export var health: float:
	set(value):
		health = clampf(value, 0.0, max_health)
		health_changed.emit(health)


# Attack
signal attack_flat_changed(new_attack_flat: float)
signal attack_mult_changed(new_attack_mult: float)
signal attack_speed_changed(new_attack_speed: float)
@export var attack_flat: float:
	set(value):
		attack_flat = value
		attack_flat_changed.emit(attack_flat)
@export var attack_mult: float:
	set(value):
		attack_mult = value
		attack_mult_changed.emit(attack_mult)
@export var attack_speed: float:
	set(value):
		attack_speed = max(0.0, value)
		attack_speed_changed.emit(attack_speed)


# Speed
signal move_speed_changed(new_move_speed: float)
@export var move_speed: float:
	set(value):
		move_speed = value
		move_speed_changed.emit(move_speed)


var effect_list:Array[BattleEffect]

func _init() -> void:
	max_health = 20
	health = 20
	attack_flat = 1
	attack_mult = 1
	attack_speed = 5
	move_speed = 200
