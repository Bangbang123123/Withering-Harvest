class_name MenuManager extends Node

var can_pause: bool = false

enum MenuEnum {
	Death,
	Pause,
	Settings,
	MainMenu,
	Credits
}

var menus: Dictionary[MenuEnum, PackedScene] = {
	MenuEnum.Death: load("res://assets/components/menus/death_menu/death_menu.tscn"),
	MenuEnum.Pause: load("res://assets/components/menus/pause_menu/pause_menu.tscn"),
	MenuEnum.MainMenu: load("res://assets/components/menus/main_menu/main_menu.tscn"),
	MenuEnum.Settings: load("res://assets/components/menus/settings_menu/settings_menu.tscn"),
	MenuEnum.Credits: load("res://assets/components/menus/credits_menu/credits_menu.tscn")
}
var stack: Array[Menu] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameSettings.load_settings()
	GameSettings.apply()

func _unhandled_input(event: InputEvent) -> void:
	if !event.is_action_pressed("pause"): return
	
	if stack.is_empty():
		if !can_pause:
			return
		open(MenuEnum.Pause, {"can_save": _can_save()})
	elif stack.back().can_go_back:
		back()
	else:
		return
	
	get_viewport().set_input_as_handled()

func _can_save() -> bool:
	var world := get_tree().current_scene as World
	return world == null or world.allow_save

func open(menu_name: MenuEnum, data: Dictionary = {}) -> Menu:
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
	GlobalAudioComponent.musics.set_music_volume(
		0.3 if should_pause && GameSettings.music_volume > 0.3 
		else GameSettings.music_volume)
