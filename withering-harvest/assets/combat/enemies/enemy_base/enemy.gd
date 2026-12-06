class_name Enemy extends Node2D

@export var state_machine:AnimatedStateMachine
@export var 




func hit(source:Projectile) -> void:
	if source.source is Player:
		pass
