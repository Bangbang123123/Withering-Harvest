extends World

@export var room1:PackedScene

func _ready() -> void:
	create_item_drop(&"Sword",1,Vector2.ZERO)
	create_item_drop(&"WateringCan",1,Vector2.ZERO)
	#create_item_drop(&"Everbloom", 2, Vector2.ZERO)
	create_item_drop(&"SoulCrystal", 2, Vector2.ZERO)
	#create_item_drop(&"Emberbloom", 2, Vector2.ZERO)
	create_item_drop(&"DreamCrystal", 1, Vector2.ZERO)
	create_item_drop(&"FloralSword", 1, Vector2.ZERO)
	#create_item_drop(&"AstralCore", 2, Vector2.ZERO)
	create_item_drop(&"EverbloomSeeds", 2, Vector2.ZERO)
	create_item_drop(&"EmberbloomSeeds", 2, Vector2.ZERO)
	
	connect_farm_blocks.call_deferred()
	
	GlobalAudioComponent.musics.set_scene(GlobalAudioComponent.musics.SceneEnum.Farm)
	
	GlobalSaveManager.load_game()

func connect_farm_blocks() -> void:
	for i in $Systems/TileMapLayer.get_children():
		if i is FarmBlock: i.world = self

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("save"): GlobalSaveManager.save_game()
	elif Input.is_action_just_pressed("load"): GlobalSaveManager.load_game()

func exit() -> void: get_tree().quit()
