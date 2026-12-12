class_name HotbarComponent extends Node2D

# Connections
@export var player:Player
@export var interact_box:Area2D
@export var player_state_machine:AnimatedStateMachine
var active:bool = true
@warning_ignore("unused_signal") signal item_action

# List of all items stored
@export var slot_list:Dictionary[String,HotbarSlot] = {
	"idle" = null,
	"attack" = null,
	"interact" = null,
	"artifact" = null
}

# Current selected item
@export var selected_slot:HotbarSlot
@export var selected_category:StringName

func _ready() -> void:
	player_state_machine.state_changed.connect(is_active)
	for slot in slot_list:
		if slot_list[slot]:
			slot_list[slot].item_changed.connect(update_item.bind(slot))
	
	change_state("idle")

func update_item(slot_name:StringName) -> void:
	var slot:Slot = slot_list[slot_name]
	if !slot: return
	
	var item:Item = slot.item_held
	if item:
		var item_logic:UsableItem = item.item_logic
		if item_logic:
			if "player" in item_logic: item_logic.player = player
			if "hotbar" in item_logic: item_logic.hotbar = self

func is_active(state_name:StringName) -> void:
	active = state_name != &"dash" and state_name != &"defense" and state_name != &"death"
	if !active and selected_slot and selected_slot.item_held and selected_slot.item_held.item_logic: selected_slot.item_held.item_logic.stop()

func enter() -> void:
	if selected_slot and selected_slot.item_held:
		var item_logic:UsableItem = selected_slot.item_held.item_logic
		if item_logic:
			if not item_logic.stopped_use.is_connected(item_stopped):
				item_logic.stopped_use.connect(item_stopped)
			if not item_logic.started_use.is_connected(item_activated):
				item_logic.started_use.connect(item_activated)
			item_logic.activate()

func exit() -> void:
	if selected_slot and selected_slot.item_held:
		var item_logic:UsableItem = selected_slot.item_held.item_logic
		if item_logic:
			if item_logic.stopped_use.is_connected(item_stopped):
				item_logic.stopped_use.disconnect(item_stopped)
			if item_logic.started_use.is_connected(item_activated):
				item_logic.started_use.disconnect(item_activated)
			item_logic.stop()

func item_activated() -> void:
	player_state_machine.change_state(&"usingitem")
func item_stopped() -> void:
	player_state_machine.change_state(&"idle")
	change_state(&"idle")

func _input(event: InputEvent) -> void:
	if active:
		for input in slot_list:
			if input != &"idle" and event.is_action_pressed(input):
				if input == &"interact" and !slot_list[input].item_held:
					interact(null)
				if selected_slot != slot_list[input] and slot_list[input].item_held:
					change_state(input)
					return
		if selected_slot and selected_slot.item_held:
			var item_logic:UsableItem = selected_slot.item_held.item_logic
			if item_logic: item_logic.input(event)

func interact(item:ItemResource) -> void:
	var closest_body:Interactible = get_interactible(item)
	if closest_body: closest_body.interact(item)

func get_interactible(item:ItemResource) -> Interactible:
	var bodies:Array[Area2D] = interact_box.get_overlapping_areas()
	var closest_body:Interactible = null
	var distance: float = 0
	var lowest_distance: float = INF
	
	if (bodies.size() != 0):
		for body in bodies:
			if (body is Interactible && body != self):
				if (!body.is_interactible(item)):
					continue
				
				distance = body.global_position.distance_squared_to(self.global_position)
				
				if (lowest_distance > distance):
					closest_body = body
					lowest_distance = distance
	
	return closest_body


func change_state(state_name:StringName) -> void:
	if selected_category == state_name: return
	
	exit()
	selected_slot = slot_list[state_name]
	selected_category = state_name
	enter()
