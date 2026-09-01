extends Interactible
class_name FarmBlock

enum State {EMPTY, WATERED, PLANTED, READY}


@export var texture: Sprite2D
var time_planted: float
var state: State = State.EMPTY

func _process(delta: float) -> void:
	if (state == State.PLANTED):
		time_planted += delta
	
	if (time_planted > 2):
		texture.frame = 2
		state = State.READY

func is_interactible() -> bool:
	return (state == State.EMPTY || state == State.READY)

func interact() -> void:
	if (state == State.EMPTY):
		texture.frame = 1
		state = State.PLANTED
		time_planted = 0
	elif (state == State.READY):
		time_planted = 0
		texture.frame = 0
		state = State.EMPTY
