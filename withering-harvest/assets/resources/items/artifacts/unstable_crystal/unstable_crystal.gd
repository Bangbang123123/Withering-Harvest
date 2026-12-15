class_name UnstableCrystal extends UsableItem

@export var hotbar:HotbarComponent
@export var explosion:PackedScene
var charges:int = 3
@export var boom_time:Timer

func test_attack() -> void:
	if hotbar.selected_category == &"attack":
		spawn_explosion()

func activate() -> void:
	if charges > 0 and boom_time.is_stopped():
		if !hotbar.item_action.is_connected(test_attack): hotbar.item_action.connect(test_attack)
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Consumable)
		boom_time.start()
		charges -= 1
	else:
		stop()

func stop() -> void:
	stopped_use.emit()

func input(_event: InputEvent) -> void: pass

func spawn_explosion() -> void:
	var new_explosion:AttackInstance = explosion.instantiate()
	
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Explosion)
	new_explosion.damage = hotbar.player.battle_stats.attack_base * 0.1
	new_explosion.position = 30.0 * hotbar.player.direction
	add_child(new_explosion)

func _on_boom_time_timeout() -> void:
	if hotbar.item_action.is_connected(test_attack): hotbar.item_action.disconnect(test_attack)
	boom_time.stop()
