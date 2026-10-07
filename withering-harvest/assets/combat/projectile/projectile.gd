class_name Projectile extends Area2D

var direction:Vector2 = Vector2(0,1)
var speed:float = 200
var damage:float = 2
var source:Node2D

func _process(delta: float) -> void:
	position += direction * delta * speed
	if source.global_position.distance_squared_to(global_position) >= 100000000:
		delete()

func delete() -> void:
	queue_free()
