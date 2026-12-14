class_name AudioComponent extends Node

var audio_player: AudioStreamPlayer
var playback: AudioStreamPlaybackPolyphonic
var playing: Dictionary[AudiosEnum, Array] = {}
var musics:MusicController

enum AudiosEnum {
	CrystalBossSpawn,
	GolemBossGroundPunch,
	WateringcanFilling,
	WateringcanWatering,
	Harvest,
	Planting,
	Death,
	NormalAttack,
	Parry
}

@export var audios:Dictionary[AudiosEnum,AudioStream] = {
	# SFX
	# Enemies
	AudiosEnum.CrystalBossSpawn: load("res://assets/sound/sfx/enemies/sfx_crystal_boss_spawn.mp3"),
	AudiosEnum.GolemBossGroundPunch: load("res://assets/sound/sfx/enemies/sfx_golem_boss_ground_punch.mp3"),

	# Items
	AudiosEnum.WateringcanFilling: load("res://assets/sound/sfx/items/sfx_wateringcan_filling.mp3"),
	AudiosEnum.WateringcanWatering:  load("res://assets/sound/sfx/items/sfx_wateringcan_watering.mp3"),

	# Player
	AudiosEnum.Harvest: load("res://assets/sound/sfx/player/sfx_harvest.mp3"),
	AudiosEnum.Planting: load("res://assets/sound/sfx/player/sfx_planting.mp3"),
	AudiosEnum.Death: load("res://assets/sound/sfx/player/sfx_player_death.mp3"),
	AudiosEnum.NormalAttack: load("res://assets/sound/sfx/player/sfx_player_normal_attack.mp3"),
	AudiosEnum.Parry: load("res://assets/sound/sfx/player/sfx_player_parry.mp3"),
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	audio_player = AudioStreamPlayer.new()
	audio_player.bus = &"SFX"
	add_child(audio_player)
	
	var stream := AudioStreamPolyphonic.new()
	stream.polyphony = 16
	audio_player.stream = stream
	audio_player.play()
	
	playback = audio_player.get_stream_playback()
	
	musics = MusicController.new()
	musics.name = "MusicController"
	add_child(musics)

func play_sound(audio: AudiosEnum) -> int:
	var id: int = playback.play_stream(audios[audio])
	if id == AudioStreamPlaybackPolyphonic.INVALID_ID: return id
	
	if !playing.has(audio): playing[audio] = []
	# Descarta IDs de sons que já terminaram, para a lista não crescer
	playing[audio] = playing[audio].filter(playback.is_stream_playing)
	playing[audio].append(id)
	return id


func stop_specific_sound(audio: AudiosEnum) -> void:
	if !playing.has(audio): return
	for id in playing[audio]:
		if playback.is_stream_playing(id):
			playback.stop_stream(id)
	playing.erase(audio)

func stop_all_sounds() -> void:
	audio_player.stop()

func set_SFX_volume(linear: float) -> void:
	var index: int = AudioServer.get_bus_index(&"SFX")
	AudioServer.set_bus_volume_db(index, linear_to_db(linear))
