class_name NormalBullet extends AnimatedProjectile

func _ready() -> void:
	animation.play(&"default")

func hit() -> void:
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if !body is Player:
		queue_free()
