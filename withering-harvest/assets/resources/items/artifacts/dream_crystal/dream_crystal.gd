class_name DreamCrystal extends UsableItem

@export var player:Player
var charges:int = 3
var defense_time:Timer

func _ready():
	defense_time = Timer.new()
	defense_time.wait_time = 8.0
	defense_time.one_shot = true
	defense_time.timeout.connect(remove_buff)
	
	add_child(defense_time)

func stop() -> void: stopped_use.emit()

func activate() -> void:
	if charges > 0:
		charges -= 1
		defense_time.start()
		player.battle_stats.defense = 2.0
		player.battle_stats.shield += player.battle_stats.max_health * 0.2

func input(_event: InputEvent) -> void: pass

func remove_buff() -> void:
	player.battle_stats.defense = 1.0
