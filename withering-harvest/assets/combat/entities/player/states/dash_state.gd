class_name DashState extends State

@export var dash_speed:float = 7.0
@export var dash_duration:float = 0.1
@onready var player:Player = state_machine.get_parent()

func enter() -> void:
	player.velocity = player.direction * player.battle_stats.move_speed * dash_speed
	await get_tree().create_timer(dash_duration).timeout
	state_machine.change_state(&"move")
func exit() -> void: pass
func update(_delta:float) -> void: pass
func handle_input(_event:InputEvent) -> void: pass
