class_name HealingCrystal extends UsableItem

@export var player:Player
var charges:int = 3
var is_healing:bool = false
var heal_time:Timer

func _ready():
	heal_time = Timer.new()
	heal_time.wait_time = 1.5
	heal_time.one_shot = true
	heal_time.timeout.connect(heal)
	
	add_child(heal_time)

func stop() -> void:
	if is_healing:
		# Return to initial state
		player.battle_stats.move_speed *= 2
		heal_time.stop()
		is_healing = false
		stopped_use.emit()

func activate() -> void:
	if charges > 0:
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.ChargingHeal)
		player.battle_stats.move_speed *= 0.5
		heal_time.start()
		is_healing = true

func input(event: InputEvent) -> void:
	if event.is_action_pressed(&"artifact"):
		activate()
	if event.is_action_released(&"artifact"):
		stop()

func heal() -> void:
	# Heal
	player.battle_stats.health += player.battle_stats.max_health * 0.5
	charges -= 1
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.ReleasingHeal)
	# Return to initial state
	player.battle_stats.move_speed *= 2
	is_healing = false
