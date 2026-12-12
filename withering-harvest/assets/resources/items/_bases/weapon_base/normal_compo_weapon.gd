@abstract class_name NormalComboWeapon extends UsableItem

@export var hotbar:HotbarComponent
@export var max_combo:int
var input_buffer:float = 0
var current_combo:int = 0
var in_attack:bool = false
var cooldown:Timer

func _ready() -> void:
	cooldown = Timer.new()
	cooldown.one_shot = true
	add_child(cooldown)

func _process(delta: float) -> void:
	input_buffer = max(0, input_buffer - delta)
func activate() -> void:
	if cooldown.is_stopped():
		started_use.emit()
		normal_attack(current_combo)
		in_attack = true
		current_combo = (current_combo + 1) % max_combo
		input_buffer = 0.0
	else:
		stop()
func stop() -> void:
	stopped_use.emit()
	in_attack = false
	input_buffer = 0.0
func input(event:InputEvent) -> void:
	if event.is_action_pressed(&"attack"):
		if !in_attack: activate()
		else: input_buffer = 0.2

func attack_stopped() -> void:
	if input_buffer: activate()
	else: stop()

@abstract func normal_attack(combo:int) -> void
