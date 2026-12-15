class_name Minimap extends Control

@export var cell_size: Vector2i = Vector2i(36, 24)
@export var cell_gap: int = 6
var visited_cells:Dictionary[Vector2i,Room] = {}

var room_grid: Dictionary[Vector2i, Room] = {}
var current_room: Room = null

func update_state(grid: Dictionary[Vector2i, Room], active_room: Room) -> void:
	room_grid = grid
	current_room = active_room
	visited_cells[grid.find_key(active_room)] = active_room
	queue_redraw()

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if room_grid.is_empty():
		return

	var min_coord: Vector2i = _get_min_coord()
	var step := Vector2(cell_size.x + cell_gap, cell_size.y + cell_gap)
	var bridge_color := Color(0.75, 0.78, 0.85, 1.0)
	var bridge_thickness: float = 4.0

	# Calculate total width of the minimap and push it to the right edge
	var grid_span := _get_max_coord() - _get_min_coord() + Vector2i.ONE
	var map_width: float = grid_span.x * step.x - cell_gap
	var right_margin: float = 20.0
	var top_margin: float = 20.0

	# Use size.x if this script is on a Control; use get_viewport_rect().size.x if on Node2D
	var available_width: float = size.x if self is Control else get_viewport_rect().size.x
	var target_x: float = available_width - map_width - right_margin
	var map_offset := Vector2(maxf(right_margin, target_x), top_margin)
	
	# 1. Draw bridges from each room to its connected neighbors
	for coord: Vector2i in room_grid.keys():
		var room: Room = room_grid[coord]
		if room == null:
			continue

		var rect_a := Rect2(map_offset + Vector2(coord - min_coord) * step, Vector2(cell_size))
		var center_a := rect_a.get_center()

		for direction in room.DIR_VECTORS:
			var neighbor: Room = null
			if room_grid.has(coord + room.DIR_VECTORS[direction]) and room.doors[direction]:
				neighbor = room_grid[coord + room.DIR_VECTORS[direction]]
			if neighbor == null:
				continue
			var neighbor_coord := _find_room_coord(neighbor)
			if neighbor_coord == Vector2i(-999999, -999999):
				continue

			var rect_b := Rect2(map_offset + Vector2(neighbor_coord - min_coord) * step, Vector2(cell_size))
			var center_b := rect_b.get_center()
			_draw_bridge_between_rects(rect_a, center_a, rect_b, center_b, bridge_color, bridge_thickness)

	# 2. Draw rooms on top so bridge ends sit cleanly under room borders
	for coord: Vector2i in room_grid.keys():
		var room: Room = room_grid[coord]
		if room == null:
			continue

		var rect := Rect2(map_offset + Vector2(coord - min_coord) * step, Vector2(cell_size))
		var fill_color := Color(0.22, 0.25, 0.32, 0.9)
		var border_color := Color(0.55, 0.62, 0.72, 1.0)

		if room == current_room:
			fill_color = Color(0.634, 0.11, 0.236, 0.95)
			border_color = Color(0.85, 1.0, 0.90, 1.0)

		draw_rect(rect, fill_color, true)
		draw_rect(rect, border_color, false, 2.0)

func _draw_bridge_between_rects(
	rect_a: Rect2,
	center_a: Vector2,
	rect_b: Rect2,
	center_b: Vector2,
	color: Color,
	thickness: float
) -> void:
	var delta := center_b - center_a
	var bridge_rect: Rect2

	if absf(delta.x) > absf(delta.y):
		# Horizontal bridge across the X gap
		var left_x: float = rect_a.end.x if delta.x > 0.0 else rect_b.end.x
		var right_x: float = rect_b.position.x if delta.x > 0.0 else rect_a.position.x
		var y_mid: float = center_a.y - thickness * 0.5
		bridge_rect = Rect2(Vector2(left_x, y_mid), Vector2(maxf(right_x - left_x, 0.0), thickness))
	else:
		# Vertical bridge across the Y gap
		var top_y: float = rect_a.end.y if delta.y > 0.0 else rect_b.end.y
		var bottom_y: float = rect_b.position.y if delta.y > 0.0 else rect_a.position.y
		var x_mid: float = center_a.x - thickness * 0.5
		bridge_rect = Rect2(Vector2(x_mid, top_y), Vector2(thickness, maxf(bottom_y - top_y, 0.0)))

	if bridge_rect.size.x > 0.0 and bridge_rect.size.y > 0.0:
		draw_rect(bridge_rect, color, true)

func _find_room_coord(target_room: Room) -> Vector2i:
	for coord: Vector2i in room_grid.keys():
		if room_grid[coord] == target_room:
			return coord
	return Vector2i(-999999, -999999)

func _get_min_coord() -> Vector2i:
	var keys := room_grid.keys()
	var min_c: Vector2i = keys[0]
	for coord: Vector2i in keys:
		min_c.x = min(min_c.x, coord.x)
		min_c.y = min(min_c.y, coord.y)
	return min_c

func _get_max_coord() -> Vector2i:
	var keys := visited_cells.keys()
	if keys.is_empty():
		return Vector2i.ZERO

	var max_coord: Vector2i = keys[0]
	for coord: Vector2i in keys:
		if room_grid.get(coord) == null:
			continue
		max_coord.x = maxi(max_coord.x, coord.x)
		max_coord.y = maxi(max_coord.y, coord.y)

	return max_coord
