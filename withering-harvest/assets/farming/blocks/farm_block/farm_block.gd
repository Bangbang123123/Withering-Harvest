extends Interactible
class_name FarmBlock

enum FarmState {EMPTY, WATERED, PLANTED, READY}

var watering_can:Item = load("res://assets/resources/items/tools/watering_can/watering_can.tscn").instantiate()
@export var texture: Sprite2D
var time_planted: float
var state: FarmState = FarmState.EMPTY

func _process(delta: float) -> void:
	if (state == FarmState.WATERED):
		time_planted += delta
	
	if (time_planted > 2):
		texture.frame = 2
		time_planted = 0
		state = FarmState.READY
		print("ficou ready")

func is_interactible(_item: ItemResource) -> bool:
	return !(state == FarmState.WATERED)

func interact(item: ItemResource) -> bool:
	if state == FarmState.EMPTY and item.category == ItemResource.Category.CULTIVE:
		texture.frame = 1
		state = FarmState.PLANTED
		return true
	elif state == FarmState.READY:
		texture.frame = 0
		state = FarmState.EMPTY
		print("abababba")
		return true
	elif state == FarmState.PLANTED and item == watering_can.item_resource:
		state = FarmState.WATERED
		return true
	return false
