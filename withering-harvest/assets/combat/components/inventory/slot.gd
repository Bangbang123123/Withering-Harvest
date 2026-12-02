class_name Slot extends Button

@export var item_held:Item
var item_stack:int
@export var input_locked:bool = false
@export var output_locked:bool = false

func test_change(item:Item) -> bool:
	# No change between nulls
	# on input (item != null) there needs to be input unlocked
	# on output (item_held != null) there needs to be output unlocked
	return !(item == null && item_held == null) && (item == null || !input_locked) && (item_held == null || !output_locked)
