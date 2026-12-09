class_name InteractItem extends UsableItem

@export var hotbar:HotbarComponent
@export var interact_box:Area2D

func stop() -> void: stopped_use.emit()
func activate() -> void:
	var closest_body:Interactible = get_interactible()
	if closest_body: closest_body.interact(hotbar.selected_slot.item_held.item_resource)

func get_interactible() -> Interactible:
	var bodies:Array[Area2D] = interact_box.get_overlapping_areas()
	var closest_body:Interactible = null
	var distance: float = 0
	var lowest_distance: float = INF
	
	if (bodies.size() != 0):
		for body in bodies:
			if (body is Interactible && body != self):
				if (!body.is_interactible(hotbar.selected_slot.item_held.item_resource)):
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
