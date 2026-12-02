class_name HotbarComponent extends Node2D

@export var player_state_machine:AnimatedStateMachine
@export var hotbar_state_machine:StateMachine
var active:bool = true


# TEMPORARY
@export var weapon:UsableItem
@export var artifact:UsableItem

func _ready() -> void:
	player_state_machine.state_changed.connect(is_active)
	for i in hotbar_state_machine.get_children():
		if i is ArtifactHotbarState: i.artifact = artifact
		if i is WeaponHotbarState: i.weapon = weapon

func is_active(state_name:StringName) -> void:
	active = state_name != &"dash" and state_name != &"defense" and state_name != &"death"

func _input(event:InputEvent) -> void:
	if event.is_action_pressed(&"attack") and !hotbar_state_machine.test_state(&"weapon"):
		hotbar_state_machine.change_state(&"weapon")
	elif event.is_action_pressed(&"artifact") and !hotbar_state_machine.test_state(&"artifact"):
		hotbar_state_machine.change_state(&"artifact")
