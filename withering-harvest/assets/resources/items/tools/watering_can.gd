class_name WateringCan extends UsableItem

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
		if closest_body is FarmBlock: # farm block
			if (closest_body.state == FarmBlock.FarmState.PLANTED):
				if charges > 0:
					charges -= 1
					closest_body.interact()
			# ELSE TEMPORARIO, APENAS TESTES!!!!!!!
			else:
				closest_body.interact()
		elif closest_body is Water: # water
			charges = max_charges

func get_interactible() -> Interactible:
	var bodies:Array[Area2D] = interact_box.get_overlapping_areas()
	var closest_body:Interactible = null
	var distance: float = 0
	var lowest_distance: float = INF
	
	if (bodies.size() != 0):
		for body in bodies:
			if (body is Interactible && body != self):
				if (!body.is_interactible()):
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
