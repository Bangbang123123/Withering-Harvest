extends CharacterBody2D

const SPEED = 300.0
@export var target:Node2D
@export var animation_player:AnimationPlayer
@export var attack_1_projectile:PackedScene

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
	
	if target.global_position.distance_squared_to(global_position) < 16000 and !in_attack:
		attack_1()
		in_attack = true
	


func attack_1():
	animation_player.play(&"attack_1_charge")
	await animation_player.animation_finished
	animation_player.play(&"attack_1_hold")
	await get_tree().create_timer(0.5).timeout
	animation_player.play(&"attack_1_release")
	await animation_player.animation_finished
	in_attack = false

func attack_1_action():
	var attack:Projectile = attack_1_projectile.instantiate()
	if $Sprite2D.flip_h:
		attack.position = Vector2(-100,0)
	else:
		attack.position = Vector2(100,0)
	
	attack.source = self
	self.add_child(attack)
