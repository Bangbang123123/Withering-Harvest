class_name CurvedProjectile extends Projectile

var start_pos: Vector2
var control_point: Vector2
var target_pos: Vector2
var t: float = 0.0

func _process(delta: float) -> void:
	t += delta * speed
	if t >= 1.0:
		queue_free()
	
	global_position = (1.0 - t) * (1.0 - t) * start_pos + 2.0 * (1.0 - t) * t * control_point + t * t * target_pos
