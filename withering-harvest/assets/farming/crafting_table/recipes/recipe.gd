class_name Recipe extends Resource

@export var ingredient_a:ItemResource
@export var quantity_a:int = 1
@export var ingredient_b:ItemResource
@export var quantity_b:int = 1

@export var result:PackedScene
@export var quantity_result:int = 1


func validate(item_a:Item, item_b:Item) -> bool:
	if (!item_a or !item_b): return false
	return (item_a.item_resource.name == ingredient_a.name and item_a.quantity >= quantity_a
		and item_b.item_resource.name == ingredient_b.name and item_b.quantity >= quantity_b)
		
func quantity_consumed(item_a:Item, item_b:Item) -> Vector2i:
	if validate(item_a, item_b):
		return Vector2i(quantity_a, quantity_b)
	if validate(item_b, item_a):
		return Vector2i(quantity_b, quantity_a)
	return Vector2i(-1,-1)
