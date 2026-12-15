class_name World extends Node2D

@export var item_prefab:PackedScene
@export var item_held:Slot
@export var allow_save: bool = true
var credits_boss: Node2D
var ghost: Sprite2D

@export var items:Dictionary[String,PackedScene] = {
	"EverbloomSeeds" = null,
	"SoulCrystal" = null,
	"Everbloom" = null
}

@export var player:Player

func create_item_drop(item_name:StringName,quantity:int,pos:Vector2) -> void:
	var new_item:ItemDrop = item_prefab.instantiate()
	
	assert(items.has(item_name),"No item "+ item_name +" configured")
	new_item.item = generate_item_from_name(item_name)
	new_item.item.quantity = quantity
	new_item.global_position = pos
	add_child(new_item)

func generate_item_from_name(item_name:StringName) -> Item:
	return items[item_name].instantiate()

func collect_item(item:Item) -> int:
	var i:int = player.collect_item(item)
	return i

func _ready() -> void:
	GlobalSaveManager.load_game()

func restart() -> void: get_tree().reload_current_scene()
func exit() -> void: get_tree().quit()

func play_credits(from: Node2D) -> void:
	var src := from.get_node_or_null("Sprite2D") as Sprite2D
	if src:
		ghost = Sprite2D.new()
		ghost.texture = src.texture
		ghost.hframes = src.hframes
		ghost.vframes = src.vframes
		ghost.frame = src.frame
		ghost.flip_h = src.flip_h
		ghost.global_position = src.global_position
		ghost.global_scale = src.global_scale
		ghost.z_index = 1
		add_child(ghost)
	credits_boss = from
	GlobalMenuManager.can_pause = false
	get_tree().call_group("enemies", "set_process_mode", Node.PROCESS_MODE_DISABLED)
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.z_index = 1
	
	var fade: DeathFade = player.get_node("DeathFade")
	fade.closed.connect(_open_credits, CONNECT_ONE_SHOT)
	fade.close(from, 2.5)

func _open_credits() -> void:
	if is_instance_valid(ghost): ghost.queue_free()
	GlobalAudioComponent.stop_all_sounds()
	GlobalMenuManager.open(GlobalMenuManager.MenuEnum.Credits)
