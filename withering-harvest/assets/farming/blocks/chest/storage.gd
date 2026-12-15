class_name Storage extends SaveableStorage

func _ready() -> void:
	world = get_tree().current_scene as World
	for i in get_children():
		if i is Slot:
			item_slots.append(i)
			i.pressed.connect(slot_exchange.bind(world.item_held,i))
		else:
			assert(false,"All childs of Inventory must be Slots")
	storage_id = "chest_1"
	register()

func slot_exchange(origin:Slot,destiny:Slot) -> void:
	if destiny.try_merge_from(origin): return
	if origin.test_change(destiny.item_held) and destiny.test_change(origin.item_held):
		var slot_item:Item = origin.item_held
		origin.update_item(destiny.item_held)
		destiny.update_item(slot_item)

func add_item(item: Item, quantity: int) -> int:
	var quantity_base:int = quantity
	# Failsafe to not take more than exists
	if !item: return 0
	if quantity <= 0: return 0
	
	# Fill existing partial stacks of the same item first
	for slot in item_slots:
		if quantity <= 0: break
		if slot.input_locked: continue
		
		# Check if slot holds the exact same item and has room
		if slot.item_held and slot.item_held.item_equals(item) and slot.item_held.quantity < item.item_resource.max_stack:
			var stack_space: int = item.item_resource.max_stack - slot.item_held.quantity
			var transfer_amount: int = min(quantity, stack_space)
			
			quantity -= transfer_amount
			slot.item_held.quantity += transfer_amount
			slot.update_item(slot.item_held)
	
	# Fill empty spaces with whatever quantity is left
	for slot in item_slots:
		if quantity <= 0: break
		if slot.input_locked: continue
		
		# Check if slot is completely empty
		if slot.item_held == null:
			var transfer_amount: int = min(quantity, item.item_resource.max_stack)

			var new_item: Item = item.duplicate()
			new_item.quantity = transfer_amount
			slot.update_item(new_item)
			call_deferred(&"activate_item", new_item)

			quantity -= transfer_amount
	
	return quantity_base - quantity

func count_item(item: Item) -> int:
	var total:int = 0
	for slot in item_slots:
		if slot.item_held == item:
			total += slot.item_held.quantity
	return total
func remove_item(item: Item, quantity: int) -> bool:
	if count_item(item) < quantity: return false
	# Failsafe to not take more than exists
	if quantity < 0: assert(false,"Removing negative value")
	
	# Remove existing stacks of the same item
	for slot in item_slots:
		if quantity <= 0: break
		if slot.input_locked: continue
		
		# Check if slot holds the exact same item and has room
		if slot.item_held.item_equals(item):
			var transfer_amount: int = min(quantity, slot.item_held.quantity)
			
			slot.item_held.quantity -= transfer_amount
			quantity -= transfer_amount
	
	return true
func remove_item_from_slot(slot: Slot) -> void:
	slot.item_held.queue_free.call_deferred()
	slot.update_item(null)
func add_item_to_slot(slot:Slot,item:Item) -> void:
	slot.update_item(item.duplicate())
