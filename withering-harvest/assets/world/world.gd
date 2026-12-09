class_name World extends Node2D

@export var boss_prefab:PackedScene
@export var enemy_prefab:PackedScene
@export var item_prefab:PackedScene

@export var sword:PackedScene

@export var inventory:Inventory

# Inventory
func _input(event:InputEvent) -> void:
	if event.is_action_pressed(&"inventory"):
		$Control/Inventory.visible = !$Control/Inventory.visible
func collect_item(item:Item) -> int:
	var i:int = inventory.add_item(item,item.quantity)
	return i

# Debug Buttons
func _ready() -> void:
	$Control/spawn_boss.pressed.connect(spawn_boss)
	$Control/spawn_enemy.pressed.connect(spawn_enemy)
	$Control/spawn_item.pressed.connect(spawn_item.bind(sword))
	$Control/restart.pressed.connect(restart)
	$Control/exit.pressed.connect(exit)
	
	spawn_item(sword,1)
func spawn_boss() -> void:
	var new_boss:FirstBoss = boss_prefab.instantiate()
	
	new_boss.target = $Player
	
	add_child(new_boss)
func spawn_enemy() -> void:
	var new_enemy := enemy_prefab.instantiate()
	
	new_enemy.target = $Player
	
	add_child(new_enemy)
func spawn_item(item_base:PackedScene,quantity:int) -> void:
	var item:Item = item_base.instantiate()
	
	var new_item:ItemDrop = item_prefab.instantiate()
	
	new_item.player = $Player
	new_item.world = self
	new_item.item = item
	new_item.item.quantity = quantity
	add_child(new_item)
func restart() -> void: get_tree().reload_current_scene()
func exit() -> void: get_tree().quit()
