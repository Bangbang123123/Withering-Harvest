class_name Item extends Node2D

signal quantity_changed

@export var item_resource:ItemResource
@export var item_logic:UsableItem
@export var quantity:int = 1:
	set(value):
		assert(value >= 0,"Quantity cannot be below 0")
		quantity = min(value,item_resource.max_stack)
		quantity_changed.emit()

func _init(item:Item = null,q:int = 1) -> void:
	if item:
		self.item_resource = item.item_resource
		if item.item_logic:
			self.item_logic = item.item_logic.duplicate()
		self.quantity = q


func item_equals(item:Item) -> bool:
	return (
		self.item_resource == item.item_resource
		and (
			(self.item_logic == null and item.item_logic == null)
			or (
				self.item_logic != null 
				and item.item_logic != null 
				and self.item_logic.get_script() == item.item_logic.get_script()
			)
		)
	)
