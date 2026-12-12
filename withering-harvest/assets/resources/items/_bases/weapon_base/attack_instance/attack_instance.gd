class_name AttackInstance extends Area2D
signal attack_finished
signal attack_hit(target:Node2D)

@onready var animation_player: AnimationPlayer = $AnimationPlayer
var damage:float
var speed:float = 1

func _ready() -> void:
	animation_player.play("slash")
	animation_player.speed_scale = speed
	animation_player.animation_finished.connect(
		func(_anim_name):
			attack_finished.emit()
			queue_free()
	)

func attack() -> void:
	var targets:Array[Node2D] = get_overlapping_bodies()
	
	for target in targets:
		if target.has_method(&"hit"):
			target.hit(damage)
			attack_hit.emit(target)

func cancel_attack() -> void:
	call_deferred(&"queue_free")
