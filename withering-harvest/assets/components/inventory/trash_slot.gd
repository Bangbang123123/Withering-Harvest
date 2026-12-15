class_name TrashSlot extends Slot

@export var hand: Slot
@export var blocked_items: Array[ItemResource] = []

func _ready() -> void:
	super()
	input_locked = true
	if !hand and get_parent() is Inventory:
		hand = (get_parent() as Inventory).item_held
	pressed.connect(_on_pressed)

func test_change(_item: Item) -> bool:
	return false

func accepts(item: Item) -> bool:
	for blocked in blocked_items:
		if blocked and item.item_resource.name == blocked.name:
			return false
	return true

func _on_pressed() -> void:
	if !hand and get_parent() is Inventory:
		hand = (get_parent() as Inventory).item_held
	if !hand: return
	
	var incoming: Item = hand.item_held
	var old: Item = item_held

	if incoming == null and old == null: return

	if incoming == null:
		update_item(null)
		hand.update_item(old)
	else:
		if !accepts(incoming): return
		
		hand.update_item(null)
		update_item(incoming)
		if old: old.queue_free()
