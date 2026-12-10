class_name CultiveItem extends InteractItem

func activate() -> void:
	if hotbar.selected_slot.item_held.quantity > 0:
		var closest_body:Interactible = hotbar.get_interactible(hotbar.selected_slot.item_held.item_resource)
		if closest_body and closest_body.interact(hotbar.selected_slot.item_held.item_resource):
			if closest_body is FarmBlock and closest_body.state == FarmBlock.FarmState.PLANTED:
				hotbar.selected_slot.item_held.quantity -= 1
