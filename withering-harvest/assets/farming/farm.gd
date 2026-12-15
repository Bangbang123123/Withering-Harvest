extends World

@export var room1:PackedScene

func _ready() -> void:
	connect_farm_blocks.call_deferred()
	
	GlobalAudioComponent.musics.set_scene(GlobalAudioComponent.musics.SceneEnum.Farm)
	
	GlobalSaveManager.load_game()

func connect_farm_blocks() -> void:
	for i in $Systems/TileMapLayer.get_children():
		if i is FarmBlock: i.world = self

func exit() -> void: get_tree().quit()
