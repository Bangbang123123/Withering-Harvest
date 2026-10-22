class_name PlayerAttack extends Area2D

var source:Player
var time:float
var counting_time:float = 0

func _process(delta:float) -> void:
	counting_time += delta
	if counting_time >= time:
		queue_free()

func delete() -> void:
	queue_free()
