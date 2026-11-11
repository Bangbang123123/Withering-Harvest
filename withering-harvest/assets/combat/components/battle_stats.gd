class_name BattleStats extends Resource

# Health
@export var max_health: float = 20:
	set(value):
		max_health = max(0,value)
		health = health
@export var health: float = 20:
	set(value):
		health = clamp(value,0,max_health)

# Attack
# @export var attack_mult: float
@export var attack_base: float = 1
@export var attack_speed: float = 2.5

# Speed
@export var move_speed: float = 200

func damage_action(damage:float) -> void:
	health -= damage
