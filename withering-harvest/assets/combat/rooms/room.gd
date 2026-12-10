class_name Room extends Node2D

@export var entities_layer:TileMapLayer
@export var world:World
signal door_entered(pos:Vector2)

func _ready() -> void:
	add_target_to_enemies.call_deferred()

func add_target_to_enemies() -> void:
	for i in entities_layer.get_children():
		if "target" in i: i.target = world.player
		if i is Door: i.body_entered.connect(door_enter.bind(i))

func door_enter(_body:Node2D,i:Door) -> void:
	door_entered.emit(i.global_position + Vector2(32,-32))
	i.queue_free()
