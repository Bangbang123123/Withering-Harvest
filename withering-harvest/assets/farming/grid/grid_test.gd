extends World

@export var seeds:PackedScene
@export var watering_can:PackedScene

@export var room1:PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Control/exit.pressed.connect(exit);
	spawn_item(sword,1,Vector2.ZERO)
	spawn_item(seeds,10,Vector2.ZERO)
	spawn_item(watering_can,1,Vector2.ZERO)
	
	spawn_new_room(Vector2(2496,704))
	
	connect_farm_blocks.call_deferred()

func connect_farm_blocks() -> void:
	for i in $Systems/TileMapLayer.get_children():
		if i is FarmBlock: i.world = self

func spawn_new_room(pos:Vector2) -> Room:
	var new_room:Room = room1.instantiate()
	new_room.world = self
	new_room.position = pos
	new_room.soul_crystal_item = soul_crystal_item
	new_room.seeds_item = seeds_item
	new_room.door_entered.connect(spawn_new_room)
	$Rooms.add_child(new_room)
	
	return new_room

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void: pass

func exit() -> void: get_tree().quit()
