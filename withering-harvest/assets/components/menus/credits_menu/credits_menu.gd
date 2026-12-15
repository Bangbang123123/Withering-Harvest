class_name CreditsMenu extends Menu

@export_file("main_menu.tscn") var main_menu_scene: String
@export var content: Control
@export var prompt: Label
@export var scroll_speed: float = 60.0
@export var fast_multiplier: float = 4.0
@export_range(0.0, 1.0) var stop_at: float = 0.7 
@export var input_delay: float = 0.6          

var waiting_input: bool = false
var can_continue: bool = false
var finishing: bool = false

func _ready() -> void:
	if !content: content = $Content
	if !prompt: prompt = $PressKeyLabel
	can_go_back = false
	prompt.visible = false
	content.position.y = get_viewport().get_visible_rect().size.y

func _process(delta: float) -> void:
	if finishing or waiting_input: return
	
	var speed := scroll_speed * (fast_multiplier if Input.is_action_pressed("ui_accept") else 1.0)
	content.position.y -= speed * delta
	
	var content_height := content.get_combined_minimum_size().y
	var stop_y := get_viewport().get_visible_rect().size.y * stop_at
	if content.position.y + content_height <= stop_y:
		content.position.y = stop_y - content_height
		show_prompt()

func show_prompt() -> void:
	waiting_input = true
	prompt.visible = true
	
	var blink := create_tween().set_loops()
	blink.tween_property(prompt, "modulate:a", 0.25, 0.8)
	blink.tween_property(prompt, "modulate:a", 1.0, 0.8)
	
	await get_tree().create_timer(input_delay).timeout
	can_continue = true

func _input(event: InputEvent) -> void:
	if finishing: return
	if !can_continue: return
	
	var pressed: bool = (event is InputEventKey and event.pressed and !event.echo) \
		or (event is InputEventMouseButton and event.pressed) \
		or (event is InputEventJoypadButton and event.pressed)
	if pressed:
		get_viewport().set_input_as_handled()
		finish()

func show_end() -> void:
	var content_height := content.get_combined_minimum_size().y
	content.position.y = get_viewport().get_visible_rect().size.y * stop_at - content_height
	show_prompt()

func finish() -> void:
	if finishing: return
	finishing = true
	GlobalSaveManager.set_flag("game_completed")
	GlobalSaveManager.save_game()
	GlobalAudioComponent.resume_all_sounds()
	GlobalMenuManager.close_all()
	get_tree().change_scene_to_file(main_menu_scene)
