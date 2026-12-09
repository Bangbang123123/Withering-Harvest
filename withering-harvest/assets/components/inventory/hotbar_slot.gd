class_name HotbarSlot extends Slot

enum Category { WEAPON, ARTIFACT, INTERACT }
@export var slot_category:Category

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
		) && test_category(item)

func test_category(item:Item) -> bool:
	if item and item.item_resource:
		match item.item_resource.category:
			ItemResource.Category.WEAPON: return slot_category == Category.WEAPON
			ItemResource.Category.TOOL: return slot_category == Category.INTERACT
			ItemResource.Category.CULTIVE: return slot_category == Category.INTERACT
			ItemResource.Category.ARTIFACT: return slot_category == Category.ARTIFACT
		return false
	else:
		return true

func get_input_type() -> StringName:
	match slot_category:
		Category.WEAPON: return &"attack"
		Category.INTERACT: return &"interact"
		Category.ARTIFACT: return &"artifact"
	return ""
