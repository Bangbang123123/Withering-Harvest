class_name ComboComponent extends Node

# Connections
@export var player:Player
@export var combo_steps:Array[ComboStep]

# Combo data
var array_size:int
var current_combo_step:ComboStep

# Inputs and state
var current_combo:int
var stored_input:float
var in_combo:bool = false

func _ready() -> void:
	if combo_steps == null or combo_steps.size() == 0:
		assert(false,"No combo found")
	array_size = combo_steps.size()
	current_combo = 0
	current_combo_step = combo_steps[0]

func _process(delta: float) -> void:
	if stored_input > 0:
		stored_input -= delta
	elif stored_input < 0:
		stored_input = 0

func attack_start() -> void:
	current_combo_step = combo_steps[current_combo]
	stored_input = 0
	player.update_attack(current_combo_step)
	in_combo = true

func attack_ended() -> void:
	current_combo += 1
	if current_combo >= array_size:
		current_combo = 0
	in_combo = false
	
	if stored_input > 0: attack_start()

func attack_pressed() -> void:
	stored_input = 0.3
	
	if !in_combo: attack_start()
