class_name Room extends Node2D

enum Dir { NORTH, SOUTH, EAST, WEST, NOTHING }
enum RoomType { START, NORMAL, BOSS }

const DIR_VECTORS: Dictionary[Dir, Vector2i] = {
	Dir.NORTH: Vector2i(0, -1),
	Dir.SOUTH: Vector2i(0, 1),
	Dir.EAST: Vector2i(1, 0),
	Dir.WEST: Vector2i(-1, 0),
	Dir.NOTHING: Vector2i(0, 0),
}

const OPPOSITE_DIR: Dictionary[Dir, Dir] = {
	Dir.NORTH: Dir.SOUTH,
	Dir.SOUTH: Dir.NORTH,
	Dir.EAST: Dir.WEST,
	Dir.WEST: Dir.EAST,
	Dir.NOTHING: Dir.NOTHING,
}

@onready var entities_layer: TileMapLayer = $Entities
@export var world: World
@export var doors: Dictionary[Dir, Door] = {
	Dir.NORTH: null,
	Dir.SOUTH: null,
	Dir.EAST: null,
	Dir.WEST: null,
	Dir.NOTHING: null,
}
signal door_entered(dir: Dir)

var neighbors: Dictionary[Dir, Room] = {
	Dir.NORTH: null,
	Dir.SOUTH: null,
	Dir.EAST: null,
	Dir.WEST: null,
	Dir.NOTHING: null,
}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var grid_pos: Vector2i = Vector2i.ZERO
var depth: int = 0
@export var room_type: RoomType = RoomType.START
var active_enemies: Array[Enemy] = []

func get_neighbor(dir: Dir) -> Room:
	return neighbors[dir]

func set_neighbor(dir: Dir, room: Room) -> void:
	neighbors[dir] = room

func get_door(dir: Dir) -> Door:
	return doors[dir]

func activate_room(active: bool) -> void:
	if active:
		set_deferred("process_mode",Node.PROCESS_MODE_INHERIT)
	else:
		set_deferred("process_mode",Node.PROCESS_MODE_DISABLED)
	visible = active
	$Blocks.set_deferred("enabled", active)

func _ready() -> void:
	initiate_all_objects.call_deferred()
	rng.randomize()

func initiate_all_objects() -> void:
	# Put essential variables in enemy, such as target and binding death signal
	active_enemies.clear()
	for child in entities_layer.get_children():
		if child is Enemy:
			child.target = world.player
			var enemy := child as Enemy
			if enemy.is_dead: continue
			if !active_enemies.has(enemy): active_enemies.append(enemy)
			if !enemy.died.is_connected(enemy_died.bind(enemy)): enemy.died.connect(enemy_died.bind(enemy))
	
	# Connect all door entered signals
	for child in $Doors.get_children():
		if child is Door:
			if !neighbors[child.orientation]:
				child.queue_free()
				continue
			
			if !child.body_entered.is_connected(door_enter.bind(child)):
				child.body_entered.connect(door_enter.bind(child))
			doors[child.orientation] = child
	
	unlock_doors()

func unlock_doors() -> void:
	var unlock:bool = active_enemies.is_empty()
	for door in doors:
		if doors[door]:
			doors[door].set_deferred("monitorable",unlock)
			doors[door].set_deferred("monitoring",unlock)

func enemy_died(enemy: Enemy) -> void:
	var loot: Array[Dictionary] = roll_loot(enemy.loot_table)
	for item in loot:
		var quantity: int = rng.randi_range(item["min"], item["max"])
		world.create_item_drop(item["name"], quantity, enemy.global_position)

	active_enemies.erase(enemy)
	unlock_doors()

func roll_loot(loot_table: Array[Dictionary]) -> Array[Dictionary]:
	var generated_items: Array[Dictionary] = []
	for entry in loot_table:
		if rng.randf() < entry["chance"]:
			generated_items.append(entry)
	return generated_items

func door_enter(body: Node2D, door: Door) -> void:
	if body is Player:
		door_entered.emit(door.orientation)
