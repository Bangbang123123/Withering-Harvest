class_name WateringCan extends InteractItem

var max_charges:int = 6
var charges:int = 0

func activate() -> void:
	var closest_body:Interactible = get_interactible()
	if closest_body:
		if closest_body is FarmBlock and closest_body.state == FarmBlock.FarmState.PLANTED and charges > 0:
			if closest_body.interact(hotbar.selected_slot.item_held):
				charges -= 1
		elif closest_body is Water:
			charges = max_charges
