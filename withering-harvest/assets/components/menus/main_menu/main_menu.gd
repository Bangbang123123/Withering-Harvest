extends Node2D

@export_file("grid_test.tscn") var main_menu_scene: String

@export var settings_button: Button
@export var start_button: Button
@export var quit_button: Button
@export var load_button: Button

func _ready() -> void:
	settings_button.pressed.connect(on_settings)
	start_button.pressed.connect(on_start)
	quit_button.pressed.connect(on_quit)
	load_button.pressed.connect(on_load)

func on_settings() -> void:
	pass

func on_start() -> void:
	GlobalMenuManager.close_all()
	get_tree().change_scene_to_file(main_menu_scene)

func on_quit() -> void:
	get_tree().quit()

func on_load() -> void:
	pass
