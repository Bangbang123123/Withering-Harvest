class_name CraftingTable extends Interactible

@export var world:World
@export var slot_a:Slot
@export var slot_b:Slot
@export var slot_result:Slot
@export var ui:Control
@export var recipes:Array[Recipe] = []

var current_recipe:Recipe = null
var current_quantity:Vector2i = Vector2i(-1,-1)
var crafting:bool = false

func _ready() -> void:
	world = get_tree().current_scene as World
	slot_result.input_locked = true
	
	slot_a.pressed.connect(slot_exchange.bind(world.item_held, slot_a))
	slot_b.pressed.connect(slot_exchange.bind(world.item_held, slot_b))
	slot_result.pressed.connect(get_craft)
	
	slot_a.item_changed.connect(load_result)
	slot_b.item_changed.connect(load_result)
	
	if world.player:
		world.player.hotbar.interact_box.area_exited.connect(on_area_exited)
	
	load_result()

func on_area_exited(area: Area2D) -> void:
	if area == self and ui.visible:
		close_ui()

func close_ui() -> void:
	ui.visible = false
	world.player.inventory.visible = false
	return_items()

func return_items() -> void:
	for slot in [slot_a, slot_b]:
		var item: Item = slot.item_held
		if !item: continue
		slot.update_item(null)
		
		var added: int = world.player.collect_item(item)
		if added >= item.quantity:
			item.queue_free()
		else:
			item.quantity -= added
			drop_item(item)
			
func drop_item(item: Item) -> void:
	var drop: ItemDrop = world.item_prefab.instantiate()
	drop.item = item
	drop.global_position = global_position
	world.add_child.call_deferred(drop)

func is_interactible(_item: ItemResource) -> bool:
	return true

func interact(_item: ItemResource) -> bool:
	if ui.visible:
		close_ui()
	else:
		ui.visible = true
		world.player.inventory.visible = true
	return true

func slot_exchange(origin:Slot,destiny:Slot) -> void:
	if destiny.try_merge_from(origin): return
	if origin.test_change(destiny.item_held) and destiny.test_change(origin.item_held):
		var slot_item:Item = origin.item_held
		origin.update_item(destiny.item_held)
		destiny.update_item(slot_item)

func craft(recipe:Recipe) -> Item:
	var item:Item = recipe.result.instantiate()
	item.quantity = recipe.quantity_result
	return item

func spend_items(slot:Slot, quantity:int) -> void:
	var item:Item = slot.item_held
	if (item.quantity == quantity):
		slot.update_item(null)
		item.queue_free()
	else:
		item.quantity -= quantity
		slot.update_item(item)

func load_result() -> void:
	if crafting: return
	
	current_recipe = null
	current_quantity = Vector2i(-1,-1)
	
	for recipe in recipes:
		var quantity:Vector2i = recipe.quantity_consumed(slot_a.item_held, slot_b.item_held)
		if quantity != Vector2i(-1,-1):
			current_recipe = recipe
			current_quantity = quantity
			break
	
	var old_preview: Item = slot_result.item_held
	
	if current_recipe:
		slot_result.update_item(craft(current_recipe))
	else:
		slot_result.update_item(null)
		
	if old_preview: old_preview.queue_free()
func get_craft() -> void:
	if !current_recipe or !slot_result.item_held: return
	
	var hand:Slot = world.item_held
	var crafted:Item = slot_result.item_held
	
	if hand.item_held == null:
		hand.update_item(craft(current_recipe))
	elif (hand.item_held.item_equals(crafted) and 
		  hand.item_held.quantity + crafted.quantity <= crafted.item_resource.max_stack):
		hand.item_held.quantity += crafted.quantity
		hand.update_item(hand.item_held)
	else:
		return
		
	crafting = true
	spend_items(slot_a, current_quantity.x)
	spend_items(slot_b, current_quantity.y)
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Crafting)
	crafting = false
	
	load_result()
