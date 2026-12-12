class_name Inventory extends Control

@export var player:Player
@export var hotbar:HotbarComponent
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
	
	item_held = player.get_item_held()

func _process(_delta: float) -> void:
	item_held.global_position = get_global_mouse_position() - item_held.size/2

func slot_pressed(slot:Slot) -> void:
	if slot.test_change(item_held.item_held):
		var slot_item:Item = slot.item_held
		slot.update_item(item_held.item_held)
		item_held.update_item(slot_item)
		
		activate_item(slot.item_held)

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
		if slot.item_held == null and slot.test_change(item):
			var transfer_amount: int = min(quantity, item.item_resource.max_stack)
			
			slot.item_held = item.duplicate()
			call_deferred(&"activate_item",slot.item_held)
			quantity -= transfer_amount
	
	return quantity_base - quantity

func activate_item(item:Item) -> void:
	if item and item.item_logic and !item.is_inside_tree():
		player.add_child(item)
func deactivate_item(item:Item) -> void:
	if item and item.item_logic and !item.is_inside_tree():
		player.remove_child(item)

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
			if slot.item_held.quantity == 0: player.remove_child(slot.item_held)
			quantity -= transfer_amount
	
	return true
