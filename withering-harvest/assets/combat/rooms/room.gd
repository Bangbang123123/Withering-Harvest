class_name Room extends Node2D

@export var entities_layer:TileMapLayer
@export var world:World
signal door_entered(pos:Vector2)
var rng:RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	add_target_to_enemies.call_deferred()
	rng.randomize()

func add_target_to_enemies() -> void:
	for i in entities_layer.get_children():
		if "target" in i: i.target = world.player
		if i is Enemy: i.drop_items.connect(drop_loot.bind(i))
		if i is Door: i.body_entered.connect(door_enter.bind(i))

func drop_loot(enemy:Enemy) -> void:
	var loot:Array[Dictionary] = roll_loot(enemy.loot_table)
	var quantity:int = 0
	for item in loot:
		quantity = rng.randi_range(item["min"], item["max"])
		
		world.create_item_drop(item["name"],quantity,enemy.global_position)

func roll_loot(loot_table:Array[Dictionary]) -> Array[Dictionary]:
	var roll:float
	var generated_items:Array[Dictionary] = []
	for entry in loot_table:
		roll = rng.randf()
		if roll < entry["chance"]:
			generated_items.append(entry)
	
	return generated_items

func door_enter(_body:Node2D,i:Door) -> void:
	door_entered.emit(i.global_position + Vector2(32,-32))
	i.queue_free()
