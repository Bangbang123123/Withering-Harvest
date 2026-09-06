class_name Grid extends Node

# Grid pixel size
const GRID_SIZE: int = 64

# Return a grid position
static func world_to_grid(world_pos: Vector2) -> Vector2i:
	return Vector2i(world_pos.x / GRID_SIZE, world_pos.y / GRID_SIZE)

# Return a pixels coordinate
static func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(grid_pos.x * GRID_SIZE + GRID_SIZE/2, 
				   grid_pos.y * GRID_SIZE + GRID_SIZE/2)
