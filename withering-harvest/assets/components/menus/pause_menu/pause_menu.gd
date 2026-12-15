class_name PauseMenu extends Menu

@export_file("main_menu.tscn") var main_menu_scene: String

@export var resume_button: Button
@export var settings_button: Button
@export var save_button: Button
@export var menu_button: Button

var can_save: bool = true


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	resume_button.pressed.connect(on_resume)
	settings_button.pressed.connect(on_settings)
	save_button.pressed.connect(on_save)
	menu_button.pressed.connect(on_menu)
	

func on_resume() -> void:
	GlobalMenuManager.back()

func on_settings() -> void:
	GlobalMenuManager.open(GlobalMenuManager.MenuEnum.Settings)
	
func on_save() -> void:
	GlobalSaveManager.save_game()

func setup(data: Dictionary) -> void:
	can_save = data.get("can_save", true)
	save_button.visible = can_save

func on_menu() -> void:
	GlobalMenuManager.close_all()
	if can_save: GlobalSaveManager.save_game()
	get_tree().change_scene_to_file(main_menu_scene)
