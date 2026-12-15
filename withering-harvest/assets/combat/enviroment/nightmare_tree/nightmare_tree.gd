class_name NightmareTree extends Interactible

@export var drop_item: StringName = &"NightmareFruit"
@export var drop_quantity: int = 1
@export var sprite: Sprite2D
@export var base_offset: float = 35

const Z_FRONT: int = 22 
const Z_BACK: int = 20   

var used_frame: Texture = load("res://assets/combat/enviroment/nightmare_tree/nightmare_tree_no_fruit.png")
var used: bool = false


func _process(_delta: float) -> void:
	var world := get_tree().current_scene as World
	if !world or !world.player: return
	var tree_base_y: float = global_position.y + base_offset
	z_index = Z_FRONT if world.player.global_position.y < tree_base_y else Z_BACK

func is_interactible(_item: ItemResource) -> bool:
	return !used

func interact(_item: ItemResource) -> bool:
	if used: return false
	used = true
	
	var world := get_tree().current_scene as World
	world.create_item_drop(drop_item, drop_quantity, global_position)
	
	sprite.texture = used_frame
	return true
