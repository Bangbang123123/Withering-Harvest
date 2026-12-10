class_name ItemDrop extends Area2D

@export var item:Item

var velocity:float
var direction:Vector2
var speed:float = 900
var player:Player = null

func _ready() -> void:
	if item and item.item_resource: 
		$Sprite2D.texture = item.item_resource.icon
		velocity = randf_range(50.0,200.0)
		direction = Vector2.from_angle(randf_range(0,2 * PI))

func _process(delta: float) -> void:
	if velocity >= 0:
		position += direction * velocity * delta
		velocity -= delta * 100.0
	elif player:
		direction = (player.global_position - global_position).normalized()
		position += direction * speed * delta
		if global_position.distance_squared_to(player.global_position) < 2500:
			collect_item()

func collect_item() -> void:
	var quantity_left:int = player.collect_item(item)
	item.quantity -= quantity_left
	if item.quantity <= 0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body
