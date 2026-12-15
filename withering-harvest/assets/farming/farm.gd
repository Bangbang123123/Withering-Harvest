extends World

@export var room1:PackedScene

func _ready() -> void:
	connect_farm_blocks.call_deferred()
	GlobalAudioComponent.musics.set_scene(GlobalAudioComponent.musics.SceneEnum.Farm)
	
	GlobalSaveManager.load_game()
	
	if !GlobalSaveManager.has_flag("starter_items"):
		GlobalSaveManager.set_flag("starter_items")
		create_item_drop(&"Sword", 1, player.global_position)
		create_item_drop(&"WateringCan", 1, player.global_position)
	create_item_drop(&"EverbloomSeeds", 10, player.global_position)

func connect_farm_blocks() -> void:
	for i in $Systems/TileMapLayer.get_children():
		if i is FarmBlock: i.world = self

func exit() -> void: get_tree().quit()
