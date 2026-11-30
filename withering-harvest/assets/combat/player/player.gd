class_name Player extends CharacterBody2D

# Connections
enum INPUT_STATES {IDLE, MOVE, DASH, ATTACK, DEFENSE}
const states := {
	IDLE = &"idle",
	MOVE = &"move",
	DASH = &"dash",
	ATTACK = &"attack",
	DEFENSE = &"defense"
}
@export var interact_box: Area2D
@export var dash_timer:Timer
@export var defense_cooldown:Timer
@export var weapon:AxeWeapon
@export var state_machine:StateMachine
@export var animation_player:AnimationPlayer

# Movement
var parry_window:float = 0.5
var current_speed:float = 0
var direction:Vector2 = Vector2(0,0)
const acceleration:float = 2000
const friction:float = 2000

# Sounds
@export var audio:AudioComponent
@export var death_sound:AudioStream = preload("res://assets/combat/components/sound/sfx_player_death.mp3")
@export var parry_sound:AudioStream = preload("res://assets/combat/components/sound/sfx_player_parry.mp3")
@export var attack_sound:AudioStream = preload("res://assets/combat/components/sound/sfx_player_normal_attack.mp3")


# Stats
@export var battle_stats:BattleStats

# TEMPORARY
var is_dead:bool = false
func _ready() -> void:
	$ProgressBar.max_value = battle_stats.max_health

func _physics_process(delta: float) -> void:
	$charge.value = weapon.charge_time
	$combo.value = weapon.combo_stacks
	$Hotbar.rotation = direction.angle()
	weapon.rotation = direction.angle()
	
	if !is_dead:
		# Movement
		if !state_machine.test_state(states.MOVE) and !state_machine.test_state(states.DASH):
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		move_and_slide()
		
		# Interact
		if (Input.is_action_just_pressed("interact")):
			var target:Interactible = get_interactible()
			if target != null: target.interact()
		
		# TEMPORARY
		$ProgressBar.value = battle_stats.health
		$Sprite2D.flip_h = direction.x < 0
		
		if battle_stats.health <= 0:
			death()


# Attack and defense
func hit(source:Projectile) -> void:
	if !is_dead:
		if state_machine.current_state is DefenseState and state_machine.current_state.defense_current_time <= parry_window:
			source.hit()
			state_machine.change_state(states.IDLE)
			print("parry")
		elif !state_machine.test_state(states.DASH):
			battle_stats.health -= source.damage
			source.hit()
		print(state_machine.current_state.name)
func death() -> void:
	if !is_dead:
		is_dead = true
		$ProgressBar.visible = false
		audio.play_sound(death_sound)
		animation_player.play(&"death")

func get_interactible() -> Interactible:
	var bodies:Array[Area2D] = interact_box.get_overlapping_areas()
	var closest_body:Interactible = null
	var distance: float = 0
	var lowest_distance: float = INF
	
	if (bodies.size() != 0):
		for body in bodies:
			if (body is Interactible && body != self):
				if (!body.is_interactible()):
					continue
				
				distance = body.global_position.distance_squared_to(self.global_position)
				
				if (lowest_distance > distance):
					closest_body = body
					lowest_distance = distance
	
	return closest_body;
