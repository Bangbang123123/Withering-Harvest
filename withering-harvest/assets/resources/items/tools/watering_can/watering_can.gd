class_name WateringCan extends InteractItem

var max_charges:int = 6
var charges:int = 0
@export var empty_png: Texture2D
@export var full_png: Texture2D
@export var halved_png: Texture2D

func _ready() -> void:
	update_view()

func activate() -> void:
	var closest_body:Interactible = hotbar.get_interactible(hotbar.selected_slot.item_held.item_resource)
	if closest_body:
		if closest_body is FarmBlock:
			if charges > 0 and closest_body.state == FarmBlock.FarmState.PLANTED:
				if closest_body.interact(hotbar.selected_slot.item_held.item_resource):
					charges -= 1
					update_view()
					GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.WateringcanWatering)
					return
			if closest_body.state == FarmBlock.FarmState.READY:
				closest_body.interact(null)
		elif closest_body is Water:
			if charges == max_charges: return
			charges = max_charges
			update_view()
			GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.WateringcanFilling)
		else:
			closest_body.interact(hotbar.selected_slot.item_held.item_resource)

func update_view() -> void:
	if hotbar and hotbar.selected_slot and hotbar.selected_slot.item_held:
		if charges == 0:
			self.hotbar.selected_slot.item_held.item_resource.icon = empty_png
		elif charges <= 3:
			self.hotbar.selected_slot.item_held.item_resource.icon = halved_png
		elif charges > 3:
			self.hotbar.selected_slot.item_held.item_resource.icon = full_png
		
		self.hotbar.selected_slot.update_view()
