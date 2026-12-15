class_name Slot extends TextureButton

@warning_ignore("unused_signal")
signal item_changed

@export var empty_slot:Texture
@export var item_held:Item:
	set(value):
		item_held = value
		call_deferred("update_view")
@export var input_locked:bool = false
@export var output_locked:bool = false

func _ready() -> void:
	update_view()

func update_item(item:Item) -> void:
	if item_held and item_held.quantity_changed.is_connected(update_view):
		item_held.quantity_changed.disconnect(update_view)
	
	item_held = item
	
	if item_held and not item_held.quantity_changed.is_connected(update_view):
		item_held.quantity_changed.connect(update_view)
	
	item_changed.emit()

func update_view() -> void:
	if item_held:
		if item_held.quantity == 0:
			item_held.call_deferred(&"queue_free")
			item_held = null
			texture_normal = empty_slot
			$Label.text = ""
		else:
			texture_normal = item_held.item_resource.icon
			if item_held.quantity != 1:
				$Label.text = str(item_held.quantity)
			else:
				$Label.text = ""
	else:
		texture_normal = empty_slot
		$Label.text = ""

func test_change(item:Item) -> bool:
	# No change between nulls
	# on input (item != null) there needs to be input unlocked
	# on output (item_held != null) there needs to be output unlocked
	return !(
			item == null && item_held == null
		) && (
			item == null || !input_locked
		) && (
			item_held == null || !output_locked
		)

func try_merge_from(hand: Slot) -> bool:
	var incoming: Item = hand.item_held
	if incoming == null or item_held == null: return false
	if input_locked: return false
	if !item_held.item_equals(incoming): return false
	
	var space: int = item_held.item_resource.max_stack - item_held.quantity
	if space <= 0: return false
	
	var moved: int = min(space, incoming.quantity)
	item_held.quantity += moved
	if moved >= incoming.quantity:
		hand.update_item(null)
		incoming.queue_free()
	else:
		incoming.quantity -= moved
	
	item_changed.emit()
	return true
