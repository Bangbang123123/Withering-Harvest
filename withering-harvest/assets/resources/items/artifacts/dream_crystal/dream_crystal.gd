class_name DreamCrystal extends UsableItem

@export var player:Player
var charges:int = 3
@export var defense_time:Timer

func stop() -> void: stopped_use.emit()

func activate() -> void:
	if charges > 0:
		charges -= 1
		defense_time.start()
		player.battle_stats.defense = 2.0
		player.battle_stats.shield += player.battle_stats.max_health * 0.2

func input(_event: InputEvent) -> void: pass

func _on_defense_time_timeout() -> void:
	player.battle_stats.defense = 1.0
