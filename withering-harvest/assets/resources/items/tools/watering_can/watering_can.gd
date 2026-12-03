class_name WateringCan extends UsableItem

var item:Item = load("res://assets/resources/items/tools/watering_can/watering_can.tres")
@export var interact_box:Area2D
var max_charges:int = 6
var charges:int = 0:
	set(value):
		charges = value
		$"../../water".value = value


func stop() -> void: stopped_use.emit()
func activate() -> void:
	var closest_body:Interactible = get_interactible()
	if closest_body:
		if closest_body is FarmBlock and closest_body.state == FarmBlock.FarmState.PLANTED and charges > 0:
			if closest_body.interact(item):
				charges -= 1
		elif closest_body is Water:
			charges = max_charges

func get_interactible() -> Interactible:
	var bodies:Array[Area2D] = interact_box.get_overlapping_areas()
	var closest_body:Interactible = null
	var distance: float = 0
	var lowest_distance: float = INF
	
	if (bodies.size() != 0):
		for body in bodies:
			if (body is Interactible && body != self):
				if (!body.is_interactible(item)):
					continue
				
				distance = body.global_position.distance_squared_to(self.global_position)
				
				if (lowest_distance > distance):
					closest_body = body
					lowest_distance = distance
	
	return closest_body

func input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		activate()
	elif event.is_action_released("interact"):
		stop()
