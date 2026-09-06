class_name HitboxComponent extends Area2D

@export var parent:Node2D

func _ready() -> void:
	if parent == null:
		assert(false,"Parent not found on HitboxComponent")

func _on_area_entered(area: Area2D) -> void:
	print("Test: "+ str(area))
	if parent.has_method('hit'):
		var source := area.get_parent()
		parent.hit(source)
	else:
		assert(false,"Hit not found in "+ str(parent))
