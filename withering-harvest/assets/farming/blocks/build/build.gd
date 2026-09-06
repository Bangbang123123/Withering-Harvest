extends StaticBody2D


func _process(_delta: float) -> void:
	self.position = Grid.grid_to_world(get_global_mouse_position()/64)
