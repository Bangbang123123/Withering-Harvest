extends Interactible
class_name FarmBlock

enum FarmState {EMPTY, WATERED, PLANTED, READY}

@export var world:World

var watering_can:Item = load("res://assets/resources/items/tools/watering_can/watering_can.tscn").instantiate()
@export var texture: Sprite2D
var time_planted: float = 2
var state: FarmState = FarmState.EMPTY

func _process(delta: float) -> void:
	if (state == FarmState.WATERED):
		time_planted += delta
		texture.frame = floor(time_planted)
	
	if time_planted >= 5:
		texture.frame = 5
		time_planted = 2
		state = FarmState.READY

func is_interactible(_item: ItemResource) -> bool:
	return !(state == FarmState.WATERED)

func interact(item: ItemResource) -> bool:
	if state == FarmState.EMPTY and item and item.category == ItemResource.Category.CULTIVE:
		texture.frame = 1
		state = FarmState.PLANTED
		return true
	elif state == FarmState.READY:
		texture.frame = 0
		state = FarmState.EMPTY
		world.create_item_drop(create_cultive(),global_position)
		return true
	elif state == FarmState.PLANTED and item == watering_can.item_resource:
		state = FarmState.WATERED
		return true
	return false

@export var everbloom:PackedScene
func create_cultive() -> Item:
	var new_item:Item = everbloom.instantiate()
	
	new_item.quantity = 5
	return new_item
