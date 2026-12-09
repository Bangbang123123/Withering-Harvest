extends World

@export var seeds:PackedScene
@export var watering_can:PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Control/exit.pressed.connect(exit);
	spawn_item(sword,1)
	spawn_item(seeds,10)
	spawn_item(watering_can,1)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void: pass

func exit() -> void: get_tree().quit()
