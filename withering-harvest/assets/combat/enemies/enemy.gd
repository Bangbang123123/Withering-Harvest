class_name Enemy extends Node2D

@export var bullet:PackedScene

func _on_bullet_timeout() -> void:
	var new_bullet:Bullet = bullet.instantiate()
	$abab.add_child(new_bullet)

func hit(source:Node2D) -> void:
	print("abbab")
