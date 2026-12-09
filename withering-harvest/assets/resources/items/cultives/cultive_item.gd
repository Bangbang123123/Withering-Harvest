class_name CultiveItem extends InteractItem

func activate() -> void:
	print("yo?")
	if hotbar.selected_slot.item_held.quantity > 0:
		var closest_body:Interactible = get_interactible()
		if closest_body and closest_body.interact(hotbar.selected_slot.item_held.item_resource):
			hotbar.selected_slot.item_held.quantity -= 1
