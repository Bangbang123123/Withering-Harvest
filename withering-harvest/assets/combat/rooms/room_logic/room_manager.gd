class_name RoomManager extends Node2D

# Connections
@export var world: World
@export var start_room_scene: PackedScene
@export var normal_room_scenes: Array[PackedScene] = []
@export var boss_room_scene: PackedScene
@export var door_cooldown_msec: int = 250
@export var fruit_room_scene: PackedScene
@export var chest_room_scene: PackedScene
@export var fruit_room_depth: int = 5
@export var chest_room_depth: int = 5
var chest_room: bool = false
var fruit_room: bool = false
var last_entered_msec: int = -10000

# Variables
var room_grid: Dictionary[Vector2i, Room] = {}
var rooms: Array[Room] = []
var current_room: Room = null
var door_callable: Callable

func _ready() -> void:
	generate_rooms()
	for room in rooms:
		if room:
			add_child(room)
			room.activate_room(false)
	activate_start_room(world.player)
	GlobalAudioComponent.musics.set_scene(MusicController.SceneEnum.Combat)

# Activation of rooms
func activate_start_room(player: Node2D) -> void:
	var start_room: Room = room_grid.get(Vector2i.ZERO)
	assert(start_room != null, "Start room not generated at (0, 0)")
	
	enter_room(start_room, Room.Dir.WEST, player)
func enter_room(target_room: Room, arrival_door_dir: Room.Dir, player: Node2D) -> void:
	### Room change ###
	# Deactivate old
	if current_room:
		if current_room.door_entered.is_connected(door_callable):
			current_room.door_entered.disconnect(door_callable)
		current_room.activate_room(false)
		get_tree().call_group("item_drops", "queue_free")
	
	# Activate new
	current_room = target_room
	current_room.activate_room(true)
	
	# Reajust position of player
	if arrival_door_dir != Room.Dir.NOTHING:
		var entry_door: Door = current_room.get_door(arrival_door_dir)
		if entry_door:
			player.global_position = entry_door.global_position + Room.DIR_VECTORS[Room.OPPOSITE_DIR[arrival_door_dir]] * 80.0
	else:
		player.global_position = current_room.global_position + Vector2(256.0,0.0)
	
	# Connect door signals
	door_callable = _on_room_door_entered.bind(player)
	if !current_room.door_entered.is_connected(door_callable):
		current_room.door_entered.connect(door_callable)
	
	last_entered_msec = Time.get_ticks_msec()
	$CanvasLayer/Minimap.update_state(room_grid, current_room)
	
func _on_room_door_entered(dir: Room.Dir, player: Node2D) -> void:
	if !current_room: return
	
	var next_room := current_room.get_neighbor(dir)
	if next_room == null or Time.get_ticks_msec() - last_entered_msec < door_cooldown_msec: return
	
	var incoming_dir: Room.Dir = Room.OPPOSITE_DIR[dir]
	
	print(
		"[Door Debug] From %s (depth %d) via %s -> Target %s (depth %d)"
		% [
			current_room.grid_pos,
			current_room.depth,
			Room.Dir.keys()[dir],
			next_room.grid_pos if next_room else Vector2i(-999, -999),
			next_room.depth if next_room else -1,
		]
	)
	
	enter_room(next_room, incoming_dir, player)


# Generation of rooms
func generate_rooms(total_rooms: int = 25, max_depth: int = 10, seed_value: int = 0) -> void:
	clear_rooms()
	fruit_room = false
	chest_room = false
	
	var rng := RandomNumberGenerator.new()
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	
	total_rooms = max(1, total_rooms)
	max_depth = max(0, max_depth)
	
	var start := create_room(Room.RoomType.START, Vector2i.ZERO, 0, rng)
	var frontier: Array[Room] = []
	if max_depth > 0:
		frontier.append(start)
	
	var normal_budget := total_rooms - 1
	if boss_room_scene != null and total_rooms >= 2:
		normal_budget -= 1
	
	while rooms.size() - 1 < normal_budget and !frontier.is_empty():
		var source_idx := rng.randi_range(0, frontier.size() - 1)
		var source_room := frontier[source_idx]
		var open_dirs := get_open_dirs(source_room)
	
		if open_dirs.is_empty():
			frontier.remove_at(source_idx)
			continue
	
		var chosen_dir: Room.Dir = open_dirs[rng.randi_range(0, open_dirs.size() - 1)]
		var target_pos: Vector2i = source_room.grid_pos + Room.DIR_VECTORS[chosen_dir]
		var next_depth: int = source_room.depth + 1
	
		var new_room := create_room(Room.RoomType.NORMAL, target_pos, next_depth, rng)
		connect_rooms(chosen_dir, source_room, new_room)
	
		if next_depth < max_depth:
			frontier.append(new_room)

	if boss_room_scene != null and total_rooms >= 2:
		place_boss_room(rng)
		
	if fruit_room_scene and !fruit_room:
		push_warning("Nenhuma sala chegou à profundidade %d: fruit room não gerada" % fruit_room_depth)
	if chest_room_scene and !chest_room:
		push_warning("Nenhuma sala chegou à profundidade %d: chest room não gerada" % chest_room_depth)
		
		
func place_boss_room(rng: RandomNumberGenerator) -> void:
	# Candidate rooms ordered from fewest neighbors (dead ends) to most
	var candidates: Array[Room] = []
	for room in rooms:
		if room.room_type != Room.RoomType.BOSS and !get_open_dirs(room).is_empty():
			candidates.append(room)

	if candidates.is_empty():
		print("Not able to create boss room T-T")
		return

	candidates.sort_custom(func(a: Room, b: Room) -> bool:
		return count_neighbors(a) < count_neighbors(b)
	)

	# Pick among the least-connected rooms for natural dead-end placement
	var tier_count: int = mini(3, candidates.size())
	var anchor: Room = candidates[rng.randi_range(0, tier_count - 1)]
	var open_dirs: Array[Room.Dir] = get_open_dirs(anchor)
	var dir: Room.Dir = open_dirs[rng.randi_range(0, open_dirs.size() - 1)]
	var boss_pos: Vector2i = anchor.grid_pos + Room.DIR_VECTORS[dir]

	# Bypasses max_depth intentionally
	var boss_room := create_room(Room.RoomType.BOSS, boss_pos, anchor.depth + 1, rng)
	connect_rooms(dir, anchor, boss_room)
func get_open_dirs(room: Room) -> Array[Room.Dir]:
	var result: Array[Room.Dir] = []
	for dir in Room.DIR_VECTORS.keys():
		if room.get_neighbor(dir) != null: continue
		var target_pos: Vector2i = room.grid_pos + Room.DIR_VECTORS[dir]
		if is_blocked_connection(room, dir, target_pos): continue
		if !room_grid.has(target_pos):
			result.append(dir)
	return result
func count_neighbors(room: Room) -> int:
	var count:int = 0
	for dir in Room.DIR_VECTORS.keys():
		if room.get_neighbor(dir) != null:
			count += 1
	return count
func connect_rooms(dir: Room.Dir, room1: Room, room2: Room) -> void:
	var opposite: Room.Dir = Room.OPPOSITE_DIR[dir]
	assert(room1 != room2, "Cannot connect a room to itself")
	assert(room1.get_neighbor(dir) == null, "room1 already has a neighbor in direction %s" % dir)
	assert(room2.get_neighbor(opposite) == null, "room2 already has a neighbor in direction %s" % opposite)

	room1.set_neighbor(dir, room2)
	room2.set_neighbor(opposite, room1)
func create_room(room_type: Room.RoomType, pos: Vector2i, depth: int, rng: RandomNumberGenerator) -> Room:
	assert(!room_grid.has(pos), "Cannot create room on occupied cell %s" % pos)

	var scene := pick_scene(room_type, rng, depth)
	assert(scene != null, "Missing PackedScene for room_type %s" % room_type)

	var instance := scene.instantiate()
	var new_room := instance as Room
	assert(new_room != null, "Root node of %s must extend Room (got %s)" % [scene.resource_path, instance])

	new_room.world = world
	new_room.depth = depth
	new_room.room_type = room_type
	new_room.grid_pos = pos
	
	room_grid[pos] = new_room
	rooms.append(new_room)
	return new_room
func pick_scene(room_type: Room.RoomType, rng: RandomNumberGenerator, depth: int = 0) -> PackedScene:
	match room_type:
		Room.RoomType.START:
			return start_room_scene
		Room.RoomType.BOSS:
			return boss_room_scene
		_:
			if depth == fruit_room_depth and !fruit_room and fruit_room_scene:
				fruit_room = true
				return fruit_room_scene
			if depth == chest_room_depth and !chest_room and chest_room_scene:
				chest_room = true
				return chest_room_scene
			assert(!normal_room_scenes.is_empty(), "Assign at least one normal room scene")
			return normal_room_scenes[rng.randi_range(0, normal_room_scenes.size() - 1)]
func clear_rooms() -> void:
	for room in rooms:
		if is_instance_valid(room):
			room.queue_free()
	rooms.clear()
	room_grid.clear()
func is_blocked_connection(room: Room, dir: Room.Dir, target_pos: Vector2i) -> bool:
	# Prevent any room from connecting into the start room's WEST door
	return (
		target_pos == Vector2i(-1, 0)
		or room.doors[dir] == null
	)
