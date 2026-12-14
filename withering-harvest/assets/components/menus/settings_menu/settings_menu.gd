class_name SettingsMenu extends Menu

@export var master_slider: HSlider
@export var music_slider: HSlider
@export var sfx_slider: HSlider
@export var fullscreen_check: CheckBox
@export var back_button: Button


func _ready() -> void:
	for slider in [master_slider, music_slider, sfx_slider]:
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01

	master_slider.value = GameSettings.master_volume
	music_slider.value = GameSettings.music_volume
	sfx_slider.value = GameSettings.sfx_volume
	fullscreen_check.button_pressed = GameSettings.fullscreen

	master_slider.value_changed.connect(on_master_changed)
	music_slider.value_changed.connect(on_music_changed)
	sfx_slider.value_changed.connect(on_sfx_changed)
	fullscreen_check.toggled.connect(on_fullscreen_toggled)
	back_button.pressed.connect(on_back)

	master_slider.grab_focus()


# Salva ao sair, não importa como o menu foi fechado (botão ou Esc)
func _exit_tree() -> void:
	GameSettings.save_settings()


func on_master_changed(value: float) -> void:
	GameSettings.master_volume = value
	GameSettings.apply_audio()

func on_music_changed(value: float) -> void:
	GameSettings.music_volume = value
	GameSettings.apply_audio()

func on_sfx_changed(value: float) -> void:
	GameSettings.sfx_volume = value
	GameSettings.apply_audio()

func on_fullscreen_toggled(pressed: bool) -> void:
	GameSettings.fullscreen = pressed
	GameSettings.apply_video()

func on_back() -> void:
	GlobalMenuManager.back()
