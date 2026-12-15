class_name Projectile extends Area2D

@export var direction:Vector2 = Vector2(0,1)
@export var speed:float = 200
@export var damage:float = 2
@export var life_time:float = 1
var source:Node2D
var time:float

func _process(delta: float) -> void:
	time += delta
	position += direction * delta * speed
	if source and source.global_position.distance_squared_to(global_position) >= 1000000000 or time >= life_time:
		call_deferred("queue_free")

func _enter_tree() -> void:
	add_to_group("enemies")

func hit() -> void:
	call_deferred("queue_free")
