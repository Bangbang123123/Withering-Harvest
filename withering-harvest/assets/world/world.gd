class_name World extends Node2D

@export var boss_prefab:PackedScene
@export var enemy_prefab:PackedScene
@export var item_prefab:PackedScene
@export var item_held:Slot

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

# Debug Buttons
func _ready() -> void:
	var item:Item = generate_item_from_name("Sword")
	player.collect_item(item)
func spawn_boss() -> void:
	var new_boss:OvergrowthGolem = boss_prefab.instantiate()
	
	new_boss.target = $Player
	
	add_child(new_boss)
func spawn_enemy() -> void:
	var new_enemy := enemy_prefab.instantiate()
	
	new_enemy.target = $Player
	
	add_child(new_enemy)
func restart() -> void: get_tree().reload_current_scene()
func exit() -> void: get_tree().quit()
