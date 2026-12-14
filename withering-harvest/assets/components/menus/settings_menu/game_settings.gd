class_name GameSettings extends RefCounted

const PATH: String = "user://settings.cfg"

static var master_volume: float = 1.0
static var music_volume: float = 1.0
static var sfx_volume: float = 1.0
static var fullscreen: bool = false

static var music_duck: float = 1.0

static func load_settings() -> void:
	var config := ConfigFile.new()
	config.load(PATH)
	master_volume = config.get_value("audio", "master", 1.0)
	music_volume = config.get_value("audio", "music", 1.0)
	sfx_volume = config.get_value("audio", "sfx", 1.0)
	fullscreen = config.get_value("video", "fullscreen", false)

static func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "sfx", sfx_volume)
	config.set_value("video", "fullscreen", fullscreen)
	config.save(PATH)

static func apply() -> void:
	apply_audio()
	apply_video()

static func apply_audio() -> void:
	set_bus_volume(&"Master", master_volume)
	set_bus_volume(&"Music", music_volume * music_duck)
	set_bus_volume(&"SFX", sfx_volume)

static func apply_video() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

static func set_bus_volume(bus: StringName, linear: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	if index == -1: return
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(linear, 0.0001)))
