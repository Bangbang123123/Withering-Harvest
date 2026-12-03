extends Interactible
class_name FarmBlock

enum FarmState {EMPTY, WATERED, PLANTED, READY}


@export var texture: Sprite2D
var time_planted: float
var state: FarmState = FarmState.EMPTY

func _process(delta: float) -> void:
	if (state == FarmState.WATERED):
		time_planted += delta
	
	if (time_planted > 2):
		texture.frame = 2
		state = FarmState.READY

func is_interactible() -> bool:
	return (state == FarmState.EMPTY || state == FarmState.READY || state == FarmState.PLANTED)

func interact() -> void:
	if (state == FarmState.EMPTY):
		texture.frame = 1
		state = FarmState.PLANTED
		time_planted = 0
	elif (state == FarmState.READY):
		time_planted = 0
		texture.frame = 0
		state = FarmState.EMPTY
	elif (state == FarmState.PLANTED):
		state = FarmState.WATERED
		time_planted = 0
