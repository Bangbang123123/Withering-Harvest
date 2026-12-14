class_name DashState extends State

@export var dash_speed:float = 7.0
@export var dash_duration:float = 0.05
@onready var player:Player = state_machine.get_parent()
var dash_cooldown:Timer

func _ready() -> void:
	dash_cooldown = Timer.new()
	dash_cooldown.one_shot = true
	dash_cooldown.wait_time = 0.8
	add_child(dash_cooldown)
func enter() -> void:
	player.velocity = player.direction * player.battle_stats.move_speed * dash_speed
	dash_cooldown.start()
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Dash)
	await get_tree().create_timer(dash_duration).timeout
	player.velocity = player.direction * player.battle_stats.move_speed
	state_machine.change_state(&"move")
func exit() -> void: pass
func update(_delta:float) -> void: pass
func handle_input(_event:InputEvent) -> void: pass
