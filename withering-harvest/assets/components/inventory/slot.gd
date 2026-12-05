class_name Slot extends TextureButton

@export var empty_slot:Texture
@export var item_held:Item:
	set(value):
		item_held = value
		call_deferred("update_view")
@export var item_stack:int:
	set(value):
		assert(value >= 0,"Stack of item cannot be negative")
		if value == 0: item_held = null
		item_stack = value
		call_deferred("update_view")
@export var input_locked:bool = false
@export var output_locked:bool = false

func _ready() -> void:
	update_view()

func update_view() -> void:
	if item_held:
		texture_normal = item_held.icon
		$Label.text = str(item_stack)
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
