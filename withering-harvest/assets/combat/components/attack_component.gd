class_name AttackComponent extends Node

@export var state_machine:StateMachine
@export var weapon:NormalComboWeapon
var active:bool = true

func _ready() -> void:
	state_machine.state_changed.connect(is_active)

func is_active(state_name:StringName) -> void:
	active = state_name != &"dash" and state_name != &"defense" and state_name != &"death"
	if !active: weapon.cancel_attack()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"attack") and active:
		weapon.attack_just_pressed()
