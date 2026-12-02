@abstract class_name NormalComboWeapon extends Node2D

@export var max_combo:int
var input_buffer:float = 0
var current_combo:int = 0
var in_attack:bool = false
signal stop_attack

func _process(delta: float) -> void: input_buffer = max(0, input_buffer - delta)
func attack_just_pressed() -> void:
	if !in_attack:
		normal_attack(current_combo)
		in_attack = true
		current_combo = (current_combo + 1) % max_combo
	else:
		input_buffer = 0.1
func attack_stopped() -> void:
	if input_buffer:
		in_attack = true
		input_buffer = 0.0
		normal_attack(current_combo)
	else:
		in_attack = false
func cancel_attack() -> void:
	stop_attack.emit()
	in_attack = false
	input_buffer = 0.0

@abstract func normal_attack(combo:int) -> void
