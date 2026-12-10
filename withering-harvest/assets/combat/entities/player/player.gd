class_name Player extends CharacterBody2D

# Connections
enum INPUT_STATES {IDLE, MOVE, DASH, ATTACK, DEFENSE, DEATH}
const states := {
	IDLE = &"idle",
	MOVE = &"move",
	DASH = &"dash",
	ATTACK = &"attack",
	DEFENSE = &"defense",
	DEATH = &"death"
}
@export var hotbar:HotbarComponent
@export var inventory:Inventory
@export var state_machine:AnimatedStateMachine

##criar uma interact box de verdade
@export var interact_box: Area2D

# Movement
var parry_window:float = 0.5
var current_speed:float = 0
var direction:Vector2 = Vector2(0,0)
const acceleration:float = 2000
const friction:float = 2000

# Sounds
@export var audio:AudioComponent
@export var death_sound:AudioStream = preload("res://assets/components/sound/sfx_player_death.mp3")
@export var parry_sound:AudioStream = preload("res://assets/components/sound/sfx_player_parry.mp3")
@export var attack_sound:AudioStream = preload("res://assets/components/sound/sfx_player_normal_attack.mp3")

# Stats
@export var battle_stats:BattleStats

func _ready() -> void:
	$ProgressBar.max_value = battle_stats.max_health

func _physics_process(delta: float) -> void:
	
	if !state_machine.test_state(states.DEATH):
		# Movement
		if !state_machine.test_state(states.MOVE) and !state_machine.test_state(states.DASH):
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		move_and_slide()
		
		
		# TEMPORARY
		$ProgressBar.value = battle_stats.health
		$Sprite2D.flip_h = direction.x < 0
		
		if battle_stats.health <= 0:
			death()
			
		
		if (Input.is_action_just_pressed("inventory")):
			inventory.visible = !inventory.visible
			$CanvasLayer/ItemHeld.visible = !$CanvasLayer/ItemHeld.visible
		
		
		if hotbar.selected_slot == null and Input.is_action_just_pressed("interact"):
			var target_body: Node2D = get_closest_body()
			
			if (target_body is Interactible):
				target_body.interact(null)

# Attack and defense
func hit(source:Projectile) -> void:
	if !state_machine.test_state(states.DEATH):
		if state_machine.current_state is DefenseState and state_machine.current_state.defense_current_time <= parry_window:
			source.hit()
			state_machine.change_state(states.IDLE)
		elif !state_machine.test_state(states.DASH):
			battle_stats.health -= source.damage
			source.hit()
func death() -> void:
	if !state_machine.test_state(states.DEATH):
		state_machine.change_state(states.DEATH)
		$ProgressBar.visible = false
		audio.play_sound(death_sound)

func update_item_hotbar(slot:StringName) -> void:
	hotbar.update_item(slot)

func collect_item(item:Item) -> int:
	return inventory.add_item(item,item.quantity)

func get_closest_body() -> Node2D:
	
	var bodies:Array[Area2D] = interact_box.get_overlapping_areas()
	var closest_body:Node2D = null
	var distance: float = 0
	var lowest_distance: float = INF
	
	if (bodies.size() != 0):
		for body in bodies:
			
			if (body == self):
				continue
				
			if (body is Interactible):
				if (!body.is_interactible(hotbar.selected_slot)):
					continue
			
				distance = body.global_position.distance_squared_to(self.global_position)
				
				if (lowest_distance > distance):
					closest_body = body
					lowest_distance = distance
	
	return closest_body;
