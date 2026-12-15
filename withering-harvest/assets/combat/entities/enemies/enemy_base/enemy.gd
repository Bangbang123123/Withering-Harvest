class_name Enemy extends CharacterBody2D

@export var target:Node2D
@export var animation_player:AnimationPlayer
@export var battle_stats:BattleStats

@export var loot_table: Array[Dictionary] = []

var in_attack:bool = false
var is_dead:bool = false
signal died

func _enter_tree() -> void:
	add_to_group("enemies")

# Health
func hit(damage:float) -> void:
	battle_stats.health -= damage
func death() -> void:
	if is_dead: return
	is_dead = true
	set_physics_process(false)
	set_process(false)
	$ProgressBar.visible = false
	
	animation_player.play(&"death")
	await animation_player.animation_finished
	
	died.emit()
	queue_free()
