extends World

@export var room1:PackedScene

func _ready() -> void:
	$Control/exit.pressed.connect(exit);
	create_item_drop(&"Sword",1,Vector2.ZERO)
	create_item_drop(&"WateringCan",1,Vector2.ZERO)
	#create_item_drop(&"Everbloom", 2, Vector2.ZERO)
	#create_item_drop(&"SoulCrystal", 2, Vector2.ZERO)
	#create_item_drop(&"Emberbloom", 2, Vector2.ZERO)
	#create_item_drop(&"NightmareFruit", 2, Vector2.ZERO)
	#create_item_drop(&"AstralCore", 2, Vector2.ZERO)
	create_item_drop(&"EverbloomSeeds", 2, Vector2.ZERO)
	create_item_drop(&"EmberbloomSeeds", 2, Vector2.ZERO)
	
	spawn_new_room(Vector2(2496,704))
	
	connect_farm_blocks.call_deferred()
	
	GlobalAudioComponent.musics.set_scene(GlobalAudioComponent.musics.SceneEnum.Farm)
	GlobalSaveManager.register_storage("player_inventory",$Player/CanvasLayer/Inventory)
	GlobalSaveManager.register_storage("chest_1",$Chest/Storage)

func connect_farm_blocks() -> void:
	for i in $Systems/TileMapLayer.get_children():
		if i is FarmBlock: i.world = self

func spawn_new_room(pos:Vector2) -> Room:
	var new_room:Room = room1.instantiate()
	new_room.world = self
	new_room.position = pos
	new_room.door_entered.connect(spawn_new_room)
	$Rooms.add_child(new_room)
	
	return new_room

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("save"): GlobalSaveManager.save_game()
	elif Input.is_action_just_pressed("load"): GlobalSaveManager.load_game()

func exit() -> void: get_tree().quit()
