class_name CombatChest extends Interactible

@export var chest_id: String = "combat_chest"
@export var drops: Dictionary[String,int] = {"AstralCore": 1}
@export var sprite: Sprite2D
var opened_frame: Texture = load("res://assets/combat/enviroment/combat_chest/combat_chest_opened.png")

func _ready() -> void:
	refresh_visual.call_deferred()

func is_interactible(_item: ItemResource) -> bool:
	return !GlobalSaveManager.has_flag(chest_id)

func interact(_item: ItemResource) -> bool:
	if GlobalSaveManager.has_flag(chest_id): return false
	GlobalSaveManager.set_flag(chest_id)
	
	var world := get_tree().current_scene as World
	for item_name in drops:
		world.create_item_drop(item_name, drops[item_name], global_position)
	
	refresh_visual()
	return true

func refresh_visual() -> void:
	if sprite and GlobalSaveManager.has_flag(chest_id):
		sprite.texture = opened_frame
