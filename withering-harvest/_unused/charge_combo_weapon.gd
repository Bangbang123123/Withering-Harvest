@abstract class_name ChargeComboWeapon extends Node2D

@export var max_combo:int
@export var min_charge_time:float

var current_combo:int = 0
var charge_time:float = 0.0
var in_attack:bool = false
signal attack_stop

func attack_just_pressed() -> void:
	if !in_attack:
		normal_attack(current_combo)
		in_attack = true
		current_combo = (current_combo + 1) % max_combo
func attack_pressed(delta:float) -> void:
	charge_time += delta
func attack_released() -> void:
	if charge_time >= min_charge_time:
		charged_attack()
		in_attack = true
	charge_time = 0
func attack_stopped() -> void:
	in_attack = false
	attack_stop.emit()

@abstract func normal_attack(combo:int) -> void
@abstract func charged_attack() -> void
