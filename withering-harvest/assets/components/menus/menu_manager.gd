class_name MenuManager extends Node

var menus: Dictionary[StringName, PackedScene] = {
	&"Death": load("res://assets/components/menus/death_menu/death_menu.tscn"),
}
var stack: Array[Menu] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and !stack.is_empty() and stack.back().can_go_back:
		back()
		get_viewport().set_input_as_handled()

func open(menu_name: StringName, data: Dictionary = {}) -> Menu:
	assert(menus.has(menu_name), "No menu " + menu_name)

	if !stack.is_empty():
		stack.back().visible = false

	var menu: Menu = menus[menu_name].instantiate()
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu)
	menu.setup(data)

	stack.append(menu)
	update_pause()
	return menu

func back() -> void:
	if stack.is_empty(): return

	stack.pop_back().queue_free()
	if !stack.is_empty():
		stack.back().visible = true
	update_pause()

func close_all() -> void:
	while !stack.is_empty():
		stack.pop_back().queue_free()
	update_pause()

func is_open() -> bool:
	return !stack.is_empty()

func update_pause() -> void:
	var should_pause: bool = false
	for menu in stack:
		if menu.pauses_game: should_pause = true
	get_tree().paused = should_pause
