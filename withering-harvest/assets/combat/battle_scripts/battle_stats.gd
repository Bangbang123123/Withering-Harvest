class_name BattleStats extends Resource

# Health
@export var max_health: float:
	set(value):
		max_health = max(0,value)
		health = health
@export var health: float:
	set(value):
		health = clamp(value,0,max_health)

# Attack
@export var attack_base: float
# @export var attack_mult: float
@export var attack_speed: float

# Speed
@export var move_speed: float

# Create Bindable stats in the future
# var name:String
# var stat:float:
#	set(value):
#		stat = value
#		stat_changed.emit(value)
# signal stat_changed
# var effect_list:Array[BattleEffect]

func _init() -> void:
	max_health = 20
	health = 20
	attack_base = 1
	attack_speed = 5
	move_speed = 200

func damage_action(damage:float) -> void:
	health -= damage
