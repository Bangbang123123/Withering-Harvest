extends CharacterBody2D

const SPEED = 300.0
@export var target:Node2D
@export var animation_player:AnimationPlayer
@export var attack_1_projectile:PackedScene
@export var attack_2_projectile:PackedScene

var direction:Vector2
var in_attack:bool = false

func _process(_delta: float) -> void:
	if !animation_player.is_playing():
		animation_player.play(&"idle")
	
	direction = (target.global_position - global_position).normalized()
	if !in_attack:
		velocity = direction * SPEED
		$Sprite2D.flip_h = sign(direction.x) < 0
		
		move_and_slide()
		
		if target.global_position.distance_squared_to(global_position) < 16000:
			in_attack = true
			attack_1()
		elif target.global_position.distance_squared_to(global_position) > 600000:
			in_attack = true
			attack_2()


func attack_1():
	animation_player.play(&"attack_1_charge")
	await animation_player.animation_finished
	animation_player.play(&"attack_1_hold")
	await get_tree().create_timer(0.5).timeout
	animation_player.play(&"attack_1_release")
	await animation_player.animation_finished
	in_attack = false

func attack_2():
	animation_player.play(&"attack_2")
	await animation_player.animation_finished
	in_attack = false

func attack_2_action():
	var target_direction:Vector2 = (target.global_position - global_position).normalized()
	
	var tang_direction:Vector2 = Vector2(-target_direction.y, target_direction.x)
	
	var end_point:Vector2 = (6.0 * target.global_position - global_position) * 0.2
	var distance:float = (end_point - global_position).length()/2.0
	
	
	var control_point:Vector2 = (global_position + end_point) * 0.5 + (tang_direction * distance)
	spawn_curved_projectile(control_point,end_point)
	control_point = (global_position + end_point) * 0.5
	spawn_curved_projectile(control_point,end_point)
	control_point = (global_position + end_point) * 0.5 - (tang_direction * distance)
	spawn_curved_projectile(control_point,end_point)
	

func spawn_curved_projectile(control_point:Vector2,end_point:Vector2) -> void:
	var attack:CurvedProjectile = attack_2_projectile.instantiate()
	attack.global_position = global_position
	attack.start_pos = global_position
	attack.control_point = control_point
	attack.target_pos = end_point
	attack.speed = 800 / (target.global_position - global_position).length()
	
	add_child(attack)
	print("spawn")

func attack_1_action():
	var attack:Projectile = attack_1_projectile.instantiate()
	if $Sprite2D.flip_h:
		attack.position = Vector2(-100,0)
	else:
		attack.position = Vector2(100,0)
	
	attack.source = self
	self.add_child(attack)
