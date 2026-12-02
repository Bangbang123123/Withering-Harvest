class_name ArtifactComponent extends Node

@export var state_machine:StateMachine
@export var artifact:HealingCrystal

var active:bool = true

func _ready() -> void:
	state_machine.state_changed.connect(is_active)

func is_active(state_name:StringName) -> void:
	active = state_name != &"dash" and state_name != &"defense" and state_name != &"death"
	if !active: artifact.stop()

func _input(event: InputEvent) -> void:
	if active:
		if event.is_action_pressed(&"artifact"):
			artifact.activate()
		if event.is_action_released(&"artifact"):
			artifact.stop()
