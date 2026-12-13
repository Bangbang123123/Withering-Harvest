class_name NormalBullet extends AnimatedProjectile

func _ready() -> void:
	animation.play(&"default")

func hit() -> void:
	queue_free()
