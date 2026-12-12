class_name RoomManager extends Node2D

@export var world:World
@export var start_room:PackedScene
@export var possible_rooms:Dictionary[String,PackedScene] = {}
const ALL_DOORS: Array[String] = ["north", "south", "east", "west"]
const OPPOSITE_DOOR: Dictionary[String, String] = {
	"north": "south",
	"south": "north",
	"east": "west",
	"west": "east",
}

var room_grid: Dictionary[Vector2i,Room]

func generate_rooms(total_rooms: int = 8, max_depth:int = 3, seed_value: int = 0):
	var rng := RandomNumberGenerator.new()
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	total_rooms = max(1, total_rooms)
	
	var current_room:Room = add_room("start_room",Vector2i(0,0))
	
	for i in range(1,total_rooms):
		var next_door:String = pick_next_door(current_room,rng)
		
		
	

func pick_next_door(room:Room, rng:RandomNumberGenerator) -> String:
	var candidates: Array[String] = []
	
	for door in room.connections:
		if !door: candidates.append(door)
	
	return candidates[rng.randi_range(0,candidates.size())]

func connect_rooms(orientation:String,room1:Room,room2:Room) -> void:
	room1.connections[orientation] = room2
	room2.connections[OPPOSITE_DOOR[orientation]] = room2

func add_room(room_type:String,pos:Vector2i) -> Room:
	var new_room:Room = possible_rooms[room_type].instantiate()
	new_room.world = world
	
	assert(!room_grid.has(pos),"Cannot create room on same position as another room")
	room_grid[pos] = new_room
	return new_room
