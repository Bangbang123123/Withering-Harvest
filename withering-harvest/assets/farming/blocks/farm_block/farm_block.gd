extends Interactible
class_name FarmBlock

enum FarmState {EMPTY, WATERED, PLANTED, READY}

var watering_can:Item = load("res://assets/resources/items/tools/watering_can/watering_can.tres")
@export var texture: Sprite2D
var time_planted: float
var state: FarmState = FarmState.EMPTY

func _process(delta: float) -> void:
	if (state == FarmState.WATERED):
		time_planted += delta
	
	if (time_planted > 2):
		texture.frame = 2
		state = FarmState.READY

func is_interactible(_item: Item) -> bool:
	return (state == FarmState.EMPTY || state == FarmState.READY || state == FarmState.PLANTED)

func interact(item: Item) -> bool:
	if state == FarmState.EMPTY and item.category == Item.Category.CULTIVE:
			texture.frame = 1
			state = FarmState.PLANTED
			time_planted = 0
			return true
	elif state == FarmState.READY:
		time_planted = 0
		texture.frame = 0
		state = FarmState.EMPTY
		return true
	elif state == FarmState.PLANTED and item == watering_can:
		state = FarmState.WATERED
		time_planted = 0
		return true
	return false
