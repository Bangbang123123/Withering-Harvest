class_name World extends Node2D

@export var boss_prefab:PackedScene
@export var enemy_prefab:PackedScene
@export var item_prefab:PackedScene
@export var soul_crystal_item:PackedScene
@export var seeds_item:PackedScene

@export var sword:PackedScene
@export var player:Player

func create_item_drop(item:Item,pos:Vector2) -> void:
	var new_item:ItemDrop = item_prefab.instantiate()
	
	new_item.item = item
	new_item.global_position = pos
	add_child(new_item)

func collect_item(item:Item) -> int:
	var i:int = player.collect_item(item)
	return i

# Debug Buttons
func _ready() -> void:
	$Control/spawn_boss.pressed.connect(spawn_boss)
	$Control/spawn_enemy.pressed.connect(spawn_enemy)
	$Control/spawn_item.pressed.connect(spawn_item.bind(sword))
	$Control/restart.pressed.connect(restart)
	$Control/exit.pressed.connect(exit)
	
	spawn_item(sword,1,Vector2.ZERO)
func spawn_boss() -> void:
	var new_boss:FirstBoss = boss_prefab.instantiate()
	
	new_boss.target = $Player
	
	add_child(new_boss)
func spawn_enemy() -> void:
	var new_enemy := enemy_prefab.instantiate()
	
	new_enemy.target = $Player
	
	add_child(new_enemy)
func spawn_item(item_base:PackedScene,quantity:int,pos:Vector2) -> void:
	var item:Item = item_base.instantiate()
	
	var new_item:ItemDrop = item_prefab.instantiate()
	
	new_item.item = item
	new_item.item.quantity = quantity
	new_item.global_position = pos
	add_child(new_item)
func restart() -> void: get_tree().reload_current_scene()
func exit() -> void: get_tree().quit()
