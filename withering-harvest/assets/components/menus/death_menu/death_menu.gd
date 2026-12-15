class_name DeathMenu extends Menu

@export_file("main_menu.tscn") var main_menu_scene: String
@export_file("farm.tscn") var farm_scene: String

@export var item_list: VBoxContainer
@export var respawn_button: Button
@export var main_menu_button: Button


func _ready() -> void:
	respawn_button.pressed.connect(on_respawn)
	main_menu_button.pressed.connect(on_main_menu)
	respawn_button.grab_focus()

func setup(data: Dictionary) -> void:
	var lost_items: Array = data.get("lost_items", [])
	for item: Item in lost_items:
		item_list.add_child(create_row(item))

func create_row(item: Item) -> HBoxContainer:
	var row := HBoxContainer.new()

	var icon := TextureRect.new()
	icon.texture = item.item_resource.icon
	icon.custom_minimum_size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)

	var label := Label.new()
	label.text = "%s x%d" % [item.item_resource.name, item.quantity]
	row.add_child(label)

	return row

func on_respawn() -> void:
	GlobalSaveManager.save_game()
	GlobalMenuManager.close_all()
	GlobalAudioComponent.resume_all_sounds()
	get_tree().change_scene_to_file(farm_scene)

func on_main_menu() -> void:
	GlobalSaveManager.save_game()
	GlobalMenuManager.close_all()
	GlobalAudioComponent.resume_all_sounds()
	get_tree().change_scene_to_file(main_menu_scene)
