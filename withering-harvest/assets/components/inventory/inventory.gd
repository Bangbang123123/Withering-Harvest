class_name Inventory extends Control

@export var player:Player
@export var item_held:Slot
var item_slots:Array[Slot] = []
var slot_count:int = 0

func _ready() -> void:
	for i in get_children():
		if i is Slot:
			item_slots.append(i)
			i.pressed.connect(slot_pressed.bind(i))
			slot_count += 1
		else:
			assert(false,"All childs of Inventory must be Slots")

func _process(_delta: float) -> void:
	item_held.update_view()
	item_held.global_position = get_global_mouse_position() - item_held.size/2

func slot_pressed(slot:Slot) -> void:
	if slot.test_change(item_held.item_held):
		var aux:Resource = item_held.item_held
		item_held.item_held = slot.item_held
		slot.item_held = aux
		
		var aux2:int = item_held.item_stack
		item_held.item_stack = slot.item_stack
		slot.item_stack = aux2
		if slot is HotbarSlot:
			player.update_item_hotbar(slot.get_input_type())

func add_item_to_slot(origin_slot: Slot, quantity: int) -> void:
	var item: Item = origin_slot.item_held
	if quantity > origin_slot.item_stack: assert(false,"Quantity above real value not allowed")
	
	# Failsafe to not take more than exists
	quantity = min(quantity, origin_slot.item_stack)
	quantity = add_item(item,quantity)
	origin_slot.item_stack -= quantity
func add_item(item: Item, quantity: int) -> int:
	var quantity_acquired:int = quantity
	# Failsafe to not take more than exists
	if quantity <= 0: return 0
	
	# Fill existing partial stacks of the same item first
	for slot in item_slots:
		if quantity <= 0: break
		if slot.input_locked: continue
		
		# Check if slot holds the exact same item and has room
		if slot.item_held == item and slot.item_stack <= item.max_stack:
			var stack_space: int = item.max_stack - slot.item_stack
			var transfer_amount: int = min(quantity, stack_space)
			
			slot.item_stack += transfer_amount
			quantity -= transfer_amount
	
	# Fill empty spaces with whatever quantity is left
	for slot in item_slots:
		if quantity <= 0: break
		if slot.input_locked: continue
		
		# Check if slot is completely empty
		if slot.item_held == null:
			var transfer_amount: int = min(quantity, item.max_stack)
			
			slot.item_held = item
			slot.item_stack = transfer_amount
			quantity -= transfer_amount
	
	return quantity_acquired - quantity
func count_item(item: Item) -> int:
	var total:int = 0
	for slot in item_slots:
		if slot.item_held == item:
			total += slot.item_stack
	return total
func remove_item(item: Item, quantity: int) -> bool:
	if count_item(item) < quantity: return false
	# Failsafe to not take more than exists
	if quantity <= 0: assert(false,"Removing negative value")
	
	# Remove existing stacks of the same item
	for slot in item_slots:
		if quantity <= 0: break
		if slot.input_locked: continue
		
		# Check if slot holds the exact same item and has room
		if slot.item_held == item:
			var transfer_amount: int = min(quantity, slot.item_stack)
			
			slot.item_stack -= transfer_amount
			quantity -= transfer_amount
	
	return true
