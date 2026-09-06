class_name Bullet extends Node2D

var direction:Vector2 = Vector2(0,1)
var speed:float = 200
var damage:float = 2

func _process(delta: float) -> void:
	position += direction * delta * speed

func hit(source:Node2D) -> void:
	print("hehe")
