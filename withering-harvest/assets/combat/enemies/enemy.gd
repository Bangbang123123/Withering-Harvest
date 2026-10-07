class_name Enemy extends Node2D

@export var projectile:PackedScene
var timing:float = 0
@export var target:Node2D

func _process(delta:float) -> void:
	position = (position - Vector2(200,200)).rotated(delta * 5) + Vector2(200,200)
	timing += delta
	if timing >= 0.2:
		var direction:Vector2 = (target.global_position - global_position).normalized()
		for i in range(-2,3):
			create_projectile(direction.rotated(i * 0.5),400 - 100 * abs(i))
		
		timing -= 0.2

func create_projectile(direction:Vector2,speed:float) -> void:
	var new_projectile:Projectile = projectile.instantiate()
	new_projectile.source = self
	new_projectile.global_position = global_position
	new_projectile.direction = direction
	new_projectile.rotation = direction.angle()
	new_projectile.speed = speed
	$abab.add_child(new_projectile)

func hit(source:Projectile) -> void:
	if source.source is Player:
		print("abbab")
