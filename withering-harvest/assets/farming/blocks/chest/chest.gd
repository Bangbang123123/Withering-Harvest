class_name ChestBlock extends Interactible

@export var world:World
@export var storage:Storage

func _ready() -> void:
	world = get_tree().current_scene as World
	$Storage.world = world
	if world.player:
		world.player.hotbar.interact_box.area_exited.connect(on_area_exited)

func is_interactible(_item: ItemResource) -> bool:
	return true

func on_area_exited(area: Area2D) -> void:
	if area == self and $Storage.visible:
		close_ui()

func close_ui() -> void:
	$Storage.visible = false
	world.player.inventory.visible = false

func interact(_item: ItemResource) -> bool:
	if $Storage.visible:
		close_ui()
	else:
		$Storage.visible = true
		world.player.inventory.visible = true
	return true
