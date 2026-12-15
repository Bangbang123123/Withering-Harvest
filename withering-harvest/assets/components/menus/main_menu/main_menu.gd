extends Control

@export_file("farm.tscn") var main_menu_scene: String

@export var settings_button: Button
@export var new_game_button: Button
@export var quit_button: Button
@export var load_button: Button

func _ready() -> void:
	GlobalAudioComponent.resume_all_sounds()
	settings_button.pressed.connect(on_settings)
	new_game_button.pressed.connect(on_new_game)
	quit_button.pressed.connect(on_quit)
	load_button.pressed.connect(on_load)
	GlobalAudioComponent.musics.set_scene(GlobalAudioComponent.musics.SceneEnum.MainMenu)

func on_settings() -> void:
	GlobalMenuManager.open(GlobalMenuManager.MenuEnum.Settings)

func on_new_game() -> void:
	GlobalSaveManager.delete_save()
	GlobalSaveManager.save_game()
	GlobalMenuManager.close_all()
	get_tree().change_scene_to_file(main_menu_scene)

func on_quit() -> void:
	get_tree().quit()

func on_load() -> void:
	if !GlobalSaveManager.has_save(): return
	GlobalSaveManager.load_game()
	GlobalMenuManager.close_all()
	get_tree().change_scene_to_file(main_menu_scene)
