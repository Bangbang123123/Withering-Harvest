class_name AlchemyRecipes extends Resource

const PERMUTATIONS: Array = [
	[0, 1, 2, 3], [0, 1, 3, 2], [0, 2, 1, 3], [0, 2, 3, 1], [0, 3, 1, 2], [0, 3, 2, 1],
	[1, 0, 2, 3], [1, 0, 3, 2], [1, 2, 0, 3], [1, 2, 3, 0], [1, 3, 0, 2], [1, 3, 2, 0],
	[2, 0, 1, 3], [2, 0, 3, 1], [2, 1, 0, 3], [2, 1, 3, 0], [2, 3, 0, 1], [2, 3, 1, 0],
	[3, 0, 1, 2], [3, 0, 2, 1], [3, 1, 0, 2], [3, 1, 2, 0], [3, 2, 0, 1], [3, 2, 1, 0],
]

@export var ingredient_a: ItemResource
@export var quantity_a: int = 1
@export var ingredient_b: ItemResource
@export var quantity_b: int = 1
@export var ingredient_c: ItemResource
@export var quantity_c: int = 1
@export var ingredient_d: ItemResource
@export var quantity_d: int = 1

@export var result: PackedScene
@export var quantity_result: int = 1

func quantity_consumed(item_1: Item, item_2: Item, item_3: Item, item_4: Item) -> Vector4i:
	var items: Array = [item_1, item_2, item_3, item_4]
	var needs: Array = [ingredient_a, ingredient_b, ingredient_c, ingredient_d]
	var amounts: Array = [quantity_a, quantity_b, quantity_c, quantity_d]

	for p in PERMUTATIONS:
		if _fits(items, needs, amounts, p):
			var consumed: Array = [0, 0, 0, 0]
			for i in 4:
				consumed[p[i]] = amounts[i]
			return Vector4i(consumed[0], consumed[1], consumed[2], consumed[3])

	return Vector4i(-1, -1, -1, -1)

func _fits(items: Array, needs: Array, amounts: Array, p: Array) -> bool:
	for i in 4:
		var item: Item = items[p[i]]
		var need: ItemResource = needs[i]
		if !item or !need: return false
		if item.item_resource.name != need.name: return false
		if item.quantity < amounts[i]: return false
	return true
