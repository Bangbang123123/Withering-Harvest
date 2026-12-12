extends Camera2D


var speed: float = 800.0
var zoom_speed: Vector2 = Vector2(5,5)

func _process(delta: float) -> void:
	position += Input.get_vector("left","right","up","down") * speed * delta
	
	if Input.is_action_pressed("attack"):
		zoom += zoom_speed * delta
	elif Input.is_action_pressed("defense"):
		zoom -= zoom_speed * delta
