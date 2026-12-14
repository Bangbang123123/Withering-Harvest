class_name ItemDrop extends Area2D

@export var item:Item

var velocity:float
var direction:Vector2
var speed:float = 900
var player:Player = null
var retry_time:float = 0.0

func _ready() -> void:
	add_to_group("item_drops")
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
	else:
		retry_time -= delta
		if retry_time <= 0.0:
			retry_time = 0.5
			for body in get_overlapping_bodies():
				if body is Player:
					player = body
					break

func collect_item() -> void:
	var quantity_left:int = player.collect_item(item)
	GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.TakingItem)
	item.quantity -= quantity_left
	if item.quantity <= 0:
		queue_free()
	elif quantity_left == 0:
		player = null
		retry_time = 2

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body
