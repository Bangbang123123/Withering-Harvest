extends Sprite2D

var velocity: int = 200

func _ready() -> void:
	pass


func _process(delta: float) -> void:
	movement(delta)
	pass


func movement(delta: float) -> void:
	var direction: Vector2 = Input.get_vector("left", "right", "up", "down")
	position += direction * delta * velocity
