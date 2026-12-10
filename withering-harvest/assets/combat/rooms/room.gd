class_name Room extends Node2D

@export var entities_layer:TileMapLayer
@export var world:World
signal door_entered(pos:Vector2)
var rng:RandomNumberGenerator = RandomNumberGenerator.new()
var loot_table: Array[Dictionary] = [
	{ "item": &"Soul Crystal", "chance": 0.8, "min": 2, "max": 4 },
	{ "item": &"Everbloom Seeds", "chance": 0.1, "min": 1, "max": 2 },
]
var soul_crystal_item:PackedScene
var seeds_item:PackedScene

func _ready() -> void:
	add_target_to_enemies.call_deferred()
	rng.randomize()

func add_target_to_enemies() -> void:
	for i in entities_layer.get_children():
		if "target" in i: i.target = world.player
		if i is Enemy: i.drop_items.connect(drop_loot.bind(i))
		if i is Door: i.body_entered.connect(door_enter.bind(i))

func drop_loot(enemy:Enemy) -> void:
	var loot:Array[Item] = roll_loot()
	for item in loot:
		world.create_item_drop(item,enemy.global_position)

func roll_loot() -> Array[Item]:
	var roll:float
	var generated_items:Array[Item] = []
	var quantity:int
	for entry in loot_table:
		roll = rng.randf()
		if roll < entry["chance"]:
			var new_item:Item = null
			quantity = rng.randi_range(entry["min"], entry["max"])
			match entry["item"]:
				&"Soul Crystal":
					new_item = soul_crystal_item.instantiate()
					new_item.quantity = quantity
				&"Everbloom Seeds":
					new_item = seeds_item.instantiate()
					new_item.quantity = quantity
			generated_items.append(new_item)
	
	return generated_items

func door_enter(_body:Node2D,i:Door) -> void:
	door_entered.emit(i.global_position + Vector2(32,-32))
	i.queue_free()
