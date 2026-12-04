class_name HotbarComponent extends Node2D

@export var player:Player
@export var player_state_machine:AnimatedStateMachine
var active:bool = true

# List of all items stored
@export var item_list:Dictionary[String,Item] = {
	"idle" = null,
	"attack" = null,
	"interact" = null,
	"artifact" = null
}
var item_logics:Dictionary[String,UsableItem] = {}

# Current selected item
@export var selected_item:Item
var item_logic:UsableItem
@export var selected_category:StringName

func _ready() -> void:
	player_state_machine.state_changed.connect(is_active)
	for slot in item_list:
		if item_list[slot] and item_list[slot].item_logic:
			item_logics[slot] = item_list[slot].item_logic.instantiate()
			add_child(item_logics[slot])
			if "player" in item_logics[slot]: item_logics[slot].player = player
		else:
			item_logics[slot] = null
	change_state("idle")

func update_item(item:Item,slot:StringName) -> void:
	if !item_list.has(slot): assert(false,"Invalid slot")
	print(item)
	if item == item_list[slot]: return
	
	
	if item_logics[slot]:
		item_logics[slot].queue_free()
		item_logics[slot] = null
	item_list[slot] = item
	if item_list[slot] and item_list[slot].item_logic:
		item_logics[slot] = item_list[slot].item_logic.instantiate()
		add_child(item_logics[slot])
		if "player" in item_logics[slot]: item_logics[slot].player = player
	else:
		item_logics[slot] = null
	
	print(item_list[slot])

func is_active(state_name:StringName) -> void:
	active = state_name != &"dash" and state_name != &"defense" and state_name != &"death"
	if !active and item_logic: item_logic.stop()

func enter() -> void:
	if selected_item and selected_item.item_logic:
		if not item_logic.stopped_use.is_connected(item_stopped):
			item_logic.stopped_use.connect(item_stopped)
		item_logic.activate()

func exit() -> void:
	if item_logic:
		if item_logic.stopped_use.is_connected(item_stopped):
			item_logic.stopped_use.disconnect(item_stopped)
		item_logic.stop()

func item_stopped() -> void:
	exit()

func _input(event: InputEvent) -> void:
	if active:
		for input in item_list:
			if input != &"idle" and event.is_action_pressed(input) and selected_item != item_list[input]:
				change_state(input)
				return
		if item_logic: item_logic.input(event)

func change_state(state_name:StringName) -> void:
	if selected_category == state_name: return
	
	exit()
	selected_item = item_list[state_name]
	selected_category = state_name
	item_logic = item_logics[state_name]
	enter()
