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
@export var world:World
@export var state_machine:AnimatedStateMachine

##criar uma interact box de verdade
@export var interact_box: Area2D

# Movement
var parry_window:float = 0.5
var current_speed:float = 0
var direction:Vector2 = Vector2(0,0)
const acceleration:float = 4000
const friction:float = 4000

# Stats
@export var battle_stats:BattleStats

func _ready() -> void:
	$ProgressBar.max_value = battle_stats.max_health
	GlobalMenuManager.can_pause = true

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
		

# Attack and defense
func hit(source:Area2D) -> void:
	if !source is Projectile: return
	if !state_machine.test_state(states.DEATH):
		if state_machine.current_state is DefenseState and state_machine.current_state.defense_current_time <= parry_window:
			source.hit()
			GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Parry)
			state_machine.change_state(states.IDLE)
		else:
			var amount:float = source.damage / battle_stats.defense
			if battle_stats.shield > 0:
				amount = min(amount,battle_stats.shield)
				battle_stats.shield -= amount
				amount = source.damage / battle_stats.defense - amount
			battle_stats.health -= amount
			GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.PlayerHit)
			source.hit()
func direct_hit(damage:float) -> void:
	if !state_machine.test_state(states.DEATH):
		if state_machine.current_state is DefenseState and state_machine.current_state.defense_current_time <= parry_window:
			GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Parry)
			state_machine.change_state(states.IDLE)
		else:
			var amount:float = damage / battle_stats.defense
			if battle_stats.shield > 0:
				amount = min(amount,battle_stats.shield)
				battle_stats.shield -= amount
				amount = damage / battle_stats.defense - amount
			battle_stats.health -= amount
func death() -> void:
	if !state_machine.test_state(states.DEATH):
		get_tree().call_group("enemies", "set_process_mode", Node.PROCESS_MODE_DISABLED)
		state_machine.change_state(states.DEATH)
		$ProgressBar.visible = false
		GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Death)
		GlobalAudioComponent.musics.set_scene(GlobalAudioComponent.musics.SceneEnum.Death)
		await get_tree().create_timer(1).timeout
		GlobalAudioComponent.stop_all_sounds()
		if $DeathFade.closed.is_connected(show_death_menu, CONNECT_ONE_SHOT):
			$DeathFade.closed.connect(show_death_menu, CONNECT_ONE_SHOT)
		$DeathFade.close(self)
		GlobalMenuManager.can_pause = false

func show_death_menu() -> void:
	get_tree().call_group("enemies", "set_visible", false)
	var lost: Array = lose_items()
	var _menu := GlobalMenuManager.open(GlobalMenuManager.MenuEnum.Death, {"lost_items": lost}) as DeathMenu
	for item in lost: 
		item.queue_free()

func lose_items() -> Array:
	var lost: Array = []
	for slot in inventory.item_slots:
		if !slot.item_held: continue
		if slot.input_locked: continue
		
		if (slot.item_held.item_resource.category == ItemResource.Category.WEAPON
		or slot.item_held.item_resource.category == ItemResource.Category.TOOL
		or slot.item_held.item_resource.category == ItemResource.Category.ARTIFACT): continue
		
		var quantity: int = randi_range(0, slot.item_held.quantity)
		if quantity == 0: continue
		
		var copy := Item.new()
		copy.item_resource = slot.item_held.item_resource
		copy.quantity = quantity
		lost.append(copy)
		
		inventory.remove_item(slot.item_held, quantity)
	return lost

func respawn() -> void:
	get_tree().reload_current_scene()

# Connection functions
func update_item_hotbar(slot:StringName) -> void:
	hotbar.update_item(slot)
func get_item_held() -> Slot:
	return world.item_held

func collect_item(item:Item) -> int:
	return inventory.add_item(item,item.quantity)
