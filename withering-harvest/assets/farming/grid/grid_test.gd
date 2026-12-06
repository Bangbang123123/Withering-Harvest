extends World

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Control/exit.pressed.connect(exit);
	
	inventory = $Control/Inventory
	spawn_item(load("res://assets/resources/items/tools/watering_can/watering_can.tres"),1)
	spawn_item(load("res://assets/resources/items/cultives/everbloom_seeds/everbloom_seed.tres"),10)
	spawn_item(sword,1)

func collect_item(item:Item,quantity:int) -> int:
	var i:int = inventory.add_item(item,quantity)
	return i

func _input(event:InputEvent) -> void:
	if event.is_action_pressed(&"inventory"):
		$Control/Inventory.visible = !$Control/Inventory.visible

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void: pass

func exit() -> void: get_tree().quit()
