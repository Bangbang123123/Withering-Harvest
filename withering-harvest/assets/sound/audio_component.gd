class_name AudioComponent extends Node

var audio_player: AudioStreamPlayer
var playback: AudioStreamPlaybackPolyphonic
var playing: Dictionary[AudiosEnum, Array] = {}
var musics:MusicController

enum AudiosEnum {
	# Enemies
	CrystalBossSpawn,
	GolemBossGroundPunch,
	WormEnemyDropingExplosiveFruit,
	
	# Items
	WateringcanFilling,
	WateringcanWatering,
	ChargingHeal,
	Consumable,
	DropingItem,
	ReleasingHeal,
	TakingItem,
	
	# Player
	Harvest,
	Planting,
	Death,
	NormalAttack,
	Parry,
	Dash,
	FootsptepGrass
}

@export var audios:Dictionary[AudiosEnum,AudioStream] = {
	# SFX
	# Enemies
	AudiosEnum.CrystalBossSpawn: load("res://assets/sound/sfx/enemies/sfx_crystal_boss_spawn.mp3"),
	AudiosEnum.GolemBossGroundPunch: load("res://assets/sound/sfx/enemies/sfx_golem_boss_ground_punch.mp3"),
	AudiosEnum.WormEnemyDropingExplosiveFruit: load("res://assets/sound/sfx/enemies/sfx_worm_enemy_droping_explosive_fruit.wav"),

	# Items
	AudiosEnum.WateringcanFilling: load("res://assets/sound/sfx/items/sfx_wateringcan_filling.mp3"),
	AudiosEnum.WateringcanWatering:  load("res://assets/sound/sfx/items/sfx_wateringcan_watering.mp3"),
	AudiosEnum.ChargingHeal: load("res://assets/sound/sfx/items/sfx_charging_heal.mp3"),
	AudiosEnum.Consumable: load("res://assets/sound/sfx/items/sfx_consumable.mp3"),
	AudiosEnum.DropingItem: load("res://assets/sound/sfx/items/sfx_droping_item.mp3"),
	AudiosEnum.ReleasingHeal: load("res://assets/sound/sfx/items/sfx_releasing_heal.mp3"),
	AudiosEnum.TakingItem: load("res://assets/sound/sfx/items/sfx_taking_item.mp3"),

	# Player
	AudiosEnum.Harvest: load("res://assets/sound/sfx/player/sfx_harvest.mp3"),
	AudiosEnum.Planting: load("res://assets/sound/sfx/player/sfx_planting.mp3"),
	AudiosEnum.Death: load("res://assets/sound/sfx/player/sfx_player_death.mp3"),
	AudiosEnum.NormalAttack: load("res://assets/sound/sfx/player/sfx_player_normal_attack.mp3"),
	AudiosEnum.Parry: load("res://assets/sound/sfx/player/sfx_player_parry.mp3"),
	AudiosEnum.Dash: load("res://assets/sound/sfx/player/sfx_dash.mp3"),
	AudiosEnum.FootsptepGrass: load("res://assets/sound/sfx/player/sfx_footstep_grass.mp3")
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

func play_sound(audio: AudiosEnum, pitch_scale: float = 1.0) -> int:
	var id: int = playback.play_stream(audios[audio], 0.0, 0.0, pitch_scale)
	if id == AudioStreamPlaybackPolyphonic.INVALID_ID: return id
	
	if !playing.has(audio): playing[audio] = []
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

func play_sound_random_pitch(audio: AudiosEnum, min_pitch: float = 0.9, max_pitch: float = 1.1) -> int:
	var random_pitch := randf_range(min_pitch, max_pitch)
	return play_sound(audio, random_pitch)

func is_sound_playing(audio: AudiosEnum) -> bool:
	if !playing.has(audio): 
		return false
	
	playing[audio] = playing[audio].filter(playback.is_stream_playing)
	
	return !playing[audio].is_empty()
