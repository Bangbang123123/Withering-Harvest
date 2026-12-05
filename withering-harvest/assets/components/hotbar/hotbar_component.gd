class_name HotbarComponent extends Node2D

# Connections
@export var player:Player
@export var player_state_machine:AnimatedStateMachine
var active:bool = true

# List of all items stored
@export var slot_list:Dictionary[String,Slot] = {
	"idle" = null,
	"attack" = null,
	"interact" = null,
	"artifact" = null
}
var item_logics:Dictionary[String,UsableItem] = {}

# Current selected item
@export var selected_slot:HotbarSlot
var item_logic:UsableItem
@export var selected_category:StringName

func _ready() -> void:
	player_state_machine.state_changed.connect(is_active)
	for slot in slot_list:
		if slot_list[slot] and slot_list[slot].item_held and slot_list[slot].item_held.item_logic:
			item_logics[slot] = slot_list[slot].item_held.item_logic.instantiate()
			add_child(item_logics[slot])
			if "player" in item_logics[slot]: item_logics[slot].player = player
		else:
			item_logics[slot] = null
	change_state("idle")

func update_item(slot_name:StringName) -> void:
	if !slot_list.has(slot_name): assert(false,"Invalid slot")
	var item:Item = slot_list[slot_name].item_held
	
	if item_logics[slot_name]:
		item_logics[slot_name].queue_free()
		item_logics[slot_name] = null
	if item and item.item_logic:
		item_logics[slot_name] = item.item_logic.instantiate()
		add_child(item_logics[slot_name])
		if "player" in item_logics[slot_name]: item_logics[slot_name].player = player
		if "hotbar" in item_logics[slot_name]: item_logics[slot_name].hotbar = self
	else:
		item_logics[slot_name] = null

func is_active(state_name:StringName) -> void:
	active = state_name != &"dash" and state_name != &"defense" and state_name != &"death"
	if !active and item_logic: item_logic.stop()

func enter() -> void:
	if selected_slot and selected_slot.item_held and selected_slot.item_held.item_logic:
		print(selected_slot.item_held.item_logic)
		print(item_logic)
		if not item_logic.stopped_use.is_connected(item_stopped):
			item_logic.stopped_use.connect(item_stopped)
		if not item_logic.started_use.is_connected(item_activated):
			item_logic.started_use.connect(item_activated)
		item_logic.activate()

func exit() -> void:
	if item_logic:
		if item_logic.stopped_use.is_connected(item_stopped):
			item_logic.stopped_use.disconnect(item_stopped)
		if item_logic.started_use.is_connected(item_activated):
			item_logic.started_use.disconnect(item_activated)
		item_logic.stop()

func item_activated() -> void:
	player_state_machine.change_state(&"UsingItem")

func item_stopped() -> void:
	player_state_machine.change_state(&"Idle")
	change_state(&"idle")

func _input(event: InputEvent) -> void:
	if active:
		for input in slot_list:
			if input != &"idle" and event.is_action_pressed(input) and selected_slot != slot_list[input] and slot_list[input].item_held:
				change_state(input)
				return
		if item_logic: item_logic.input(event)

func change_state(state_name:StringName) -> void:
	if selected_category == state_name: return
	
	exit()
	selected_slot = slot_list[state_name]
	selected_category = state_name
	item_logic = item_logics[state_name]
	enter()
