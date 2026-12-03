class_name ItemDrop extends Area2D

@export var player:Player
@export var world:World
@export var item:Item
@export var quantity:int:
	set(value):
		quantity = min(value,item.max_stack)

var direction:Vector2
var speed:float
func _ready() -> void:
	$Sprite2D.texture = item.icon

func _process(delta: float) -> void:
	speed = max(0,300 - global_position.distance_to(player.global_position))
	direction = (player.global_position - global_position).normalized()
	position += direction * speed * delta

func collect_item() -> void:
	var quantity_left:int = world.collect_item(item,quantity)
	quantity -= quantity_left
	if quantity == 0: queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body == player: collect_item()
