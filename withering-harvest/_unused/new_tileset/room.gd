class_name Room extends Node2D

@export var entities_layer:TileMapLayer
@export var player:Player
@export var sword:Item = load("res://assets/resources/items/weapons/sword/sword.tscn").instantiate()

func _ready() -> void:
	add_target_to_enemies.call_deferred()

func add_target_to_enemies() -> void:
	for i in entities_layer.get_children():
		if i is Player:
			player = i
			break
	
	player.collect_item(sword)
	
	for i in entities_layer.get_children():
		if "target" in i: i.target = player
