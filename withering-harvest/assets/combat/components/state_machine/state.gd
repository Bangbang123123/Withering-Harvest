@abstract class_name State extends Node

@onready var state_machine:StateMachine = self.get_parent()

@abstract func enter() -> void
@abstract func exit() -> void
@abstract func update(delta:float) -> void
@abstract func handle_input(event:InputEvent) -> void
