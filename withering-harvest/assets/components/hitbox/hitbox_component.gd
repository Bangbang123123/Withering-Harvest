class_name HitboxComponent extends Area2D

@export var parent:Node2D

func _ready() -> void:
	if parent == null:
		assert(false,"Parent not found on HitboxComponent")

func _on_area_entered(area: Area2D) -> void:
	if area is Projectile:
		if parent.has_method('hit'):
			parent.hit(area)
		else:
			assert(false,"Hit not found in "+ str(parent))
