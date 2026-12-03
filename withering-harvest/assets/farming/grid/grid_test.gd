extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$exit.pressed.connect(exit);

func _input(event:InputEvent) -> void:
	if event.is_action_pressed(&"inventory"):
		$Control/Inventory.visible = !$Control/Inventory.visible

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func exit() -> void: get_tree().quit()
