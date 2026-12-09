class_name ItemDrop extends Area2D

@export var player:Node2D
@export var world:Node2D
@export var item:Item

var direction:Vector2
var speed:float
func _ready() -> void:
	if item and item.item_resource: $Sprite2D.texture = item.item_resource.icon

func _process(delta: float) -> void:
	if player:
		speed = max(0,300 - global_position.distance_to(player.global_position))
		direction = (player.global_position - global_position).normalized()
		position += direction * speed * delta

func collect_item() -> void:
	var quantity_left:int = world.collect_item(item)
	item.quantity -= quantity_left
	if item.quantity <= 0: queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body == player: collect_item()
