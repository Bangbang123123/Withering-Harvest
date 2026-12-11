class_name ChestBlock extends Interactible

@export var world:World
@export var storage:Storage

func _ready() -> void:
	$Storage.world = world

func is_interactible(_item: ItemResource) -> bool:
	return true

func interact(_item: ItemResource) -> bool:
	storage.visible = !storage.visible
	return true
