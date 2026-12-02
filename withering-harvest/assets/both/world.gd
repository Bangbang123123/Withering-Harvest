extends Node2D

@export var boss_prefab:PackedScene
@export var enemy_prefab:PackedScene

func _input(event:InputEvent) -> void:
	if event.is_action_pressed(&"inventory"):
		$Control/Inventory.visible = !$Control/Inventory.visible

func _ready() -> void:
	$Control/spawn_boss.pressed.connect(spawn_boss)
	$Control/spawn_enemy.pressed.connect(spawn_enemy)
	$Control/restart.pressed.connect(restart)
	$Control/exit.pressed.connect(exit)

func spawn_boss() -> void:
	var new_boss:FirstBoss = boss_prefab.instantiate()
	
	new_boss.target = $person
	
	add_child(new_boss)

func spawn_enemy() -> void:
	var new_enemy := enemy_prefab.instantiate()
	
	new_enemy.target = $person
	
	add_child(new_enemy)

func restart() -> void: get_tree().reload_current_scene()
func exit() -> void: get_tree().quit()
