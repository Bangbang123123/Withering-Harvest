class_name TrashSlot extends Slot

@export var hand: Slot

func _ready() -> void:
	super()
	input_locked = true
	if !hand and get_parent() is Inventory:
		hand = (get_parent() as Inventory).item_held
	pressed.connect(_on_pressed)

func test_change(_item: Item) -> bool:
	return false


func _on_pressed() -> void:
	var incoming: Item = hand.item_held
	var old: Item = item_held

	if incoming == null and old == null: return

	if incoming == null:
		update_item(null)
		hand.update_item(old)
	else:
		hand.update_item(null)
		update_item(incoming)
		if old: old.queue_free()
