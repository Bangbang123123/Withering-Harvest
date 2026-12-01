class_name DeathState extends State

@onready var player:Player = state_machine.get_parent()

func enter() -> void: pass
func exit() -> void: pass
func update(_delta:float) -> void: pass
func handle_input(_event:InputEvent) -> void: pass
