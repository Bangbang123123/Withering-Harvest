class_name InteractItem extends UsableItem

@export var hotbar:HotbarComponent

func stop() -> void: stopped_use.emit()
func activate() -> void:
	var closest_body:Interactible = hotbar.get_interactible(hotbar.selected_slot.item_held.item_resource)
	if closest_body: closest_body.interact(hotbar.selected_slot.item_held.item_resource)

func input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		activate()
	elif event.is_action_released("interact"):
		stop()
