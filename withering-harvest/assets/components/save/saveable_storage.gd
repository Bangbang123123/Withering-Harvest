@abstract class_name SaveableStorage extends Control

@export var world:World
@export var storage_id:String = ""
var item_slots:Array[Slot] = []

func serialize_storage() -> StorageSaveData:
	var data := StorageSaveData.new()
	data.storage_id = storage_id
	
	for slot in item_slots:
		var slot_data := SlotSaveData.new()
		if slot.item_held != null and slot.item_held.item_resource != null:
			slot_data.item_name = slot.item_held.item_resource.name
			slot_data.quantity = slot.item_held.quantity
			if slot.item_held and slot.item_held.item_logic and "charges" in slot.item_held.item_logic:
				slot_data.charges = slot.item_held.item_logic.charges
		data.slots.append(slot_data)
	return data

func apply_storage_data(data: StorageSaveData) -> void:
	if data == null: return
	
	for i in range(min(item_slots.size(), data.slots.size())):
		var slot: Slot = item_slots[i]
		var slot_data: SlotSaveData = data.slots[i]
		
		# Clear existing item
		if slot.item_held: remove_item_from_slot(slot)
		
		if slot_data == null or slot_data.item_name.is_empty() or slot_data.quantity <= 0: continue
		
		var item_name: StringName = slot_data.item_name
		var quantity: int = slot_data.quantity
		var new_item: Item = world.generate_item_from_name(item_name)
		new_item.quantity = quantity
		
		if new_item and new_item.item_logic and "charges" in new_item.item_logic:
			new_item.item_logic.charges = slot_data.charges
		add_item_to_slot(slot,new_item)

func register() -> void:
	assert(not storage_id.is_empty(), "%s precisa de storage_id no Inspector" % name)
	GlobalSaveManager.register_storage(storage_id, self)

func _exit_tree() -> void:
	if !storage_id.is_empty():
		GlobalSaveManager.unregister_storage(storage_id)

@abstract func remove_item_from_slot(slot: Slot) -> void
@abstract func add_item_to_slot(slot:Slot,item:Item) -> void
