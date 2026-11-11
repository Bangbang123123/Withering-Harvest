class_name PlayerAttack extends Area2D

@export var player:Player
@export var animation:AnimationPlayer
@export var shape:CollisionShape2D

func reset(combo:ComboStep) -> void:
	animation.speed_scale = player.get_attack_speed()
	animation.play(combo.animation_name)
	shape.shape.radius = combo.hitbox_radius
	position = combo.hitbox_position

func attack() -> void:
	var targets:Array[Node2D] = get_overlapping_bodies()
	
	for target in targets:
		if target.has_method(&"hit"):
			target.hit(player.get_attack_damage())

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	player.attack_ended()
