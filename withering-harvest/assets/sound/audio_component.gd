class_name AudioComponent extends Node

var audio_player: AudioStreamPlayer
var playback: AudioStreamPlaybackPolyphonic
var playing: Dictionary[AudiosEnum, Array] = {}
var musics:MusicController
var sfx_blocked: bool = false

enum AudiosEnum {
	# Enemies
	CrystalBossSpawn,
	GolemBossGroundPunch,
	GolemBossBeam,
	WormEnemyDropingExplosiveFruit,
	EnemyHit,
	Explosion,
	MagicProjectile,
	GolemBossDeath,
	Spike,
	
	# Items
	WateringcanFilling,
	WateringcanWatering,
	ChargingHeal,
	Consumable,
	DropingItem,
	ReleasingHeal,
	TakingItem,
	FloralSword,
	
	# Player
	Harvest,
	Planting,
	Death,
	NormalAttack,
	Parry,
	Dash,
	FootsptepGrass,
	PlayerHit,
	Crafting
}

@export var audios:Dictionary[AudiosEnum,AudioStream] = {
	# SFX
	# Enemies
	AudiosEnum.CrystalBossSpawn: load("res://assets/sound/sfx/enemies/sfx_crystal_boss_spawn.mp3"),
	AudiosEnum.GolemBossGroundPunch: load("res://assets/sound/sfx/enemies/sfx_golem_boss_ground_punch.mp3"),
	AudiosEnum.WormEnemyDropingExplosiveFruit: load("res://assets/sound/sfx/enemies/sfx_worm_enemy_droping_explosive_fruit.wav"),
	AudiosEnum.GolemBossBeam: load("res://assets/sound/sfx/enemies/sfx_boss_golem_beam.mp3"),
	AudiosEnum.EnemyHit: load("res://assets/sound/sfx/enemies/sfx_enemy_hit.mp3"),
	AudiosEnum.Explosion: load("res://assets/sound/sfx/enemies/sfx_explosion.mp3"),
	AudiosEnum.MagicProjectile: load("res://assets/sound/sfx/enemies/sfx_magic_projectile.mp3"),
	AudiosEnum.GolemBossDeath: load("res://assets/sound/sfx/enemies/sfx_Boss_Death.mp3"),
	AudiosEnum.Spike: load("res://assets/sound/sfx/enemies/sfx_spike.wav"),

	# Items
	AudiosEnum.WateringcanFilling: load("res://assets/sound/sfx/items/sfx_wateringcan_filling.mp3"),
	AudiosEnum.WateringcanWatering:  load("res://assets/sound/sfx/items/sfx_wateringcan_watering.mp3"),
	AudiosEnum.ChargingHeal: load("res://assets/sound/sfx/items/sfx_charging_heal.mp3"),
	AudiosEnum.Consumable: load("res://assets/sound/sfx/items/sfx_consumable.mp3"),
	AudiosEnum.DropingItem: load("res://assets/sound/sfx/items/sfx_droping_item.mp3"),
	AudiosEnum.ReleasingHeal: load("res://assets/sound/sfx/items/sfx_releasing_heal.mp3"),
	AudiosEnum.TakingItem: load("res://assets/sound/sfx/items/sfx_taking_item.mp3"),
	AudiosEnum.FloralSword: load("res://assets/sound/sfx/items/sfx_floral_sword.mp3"),

	# Player
	AudiosEnum.Harvest: load("res://assets/sound/sfx/player/sfx_harvest.mp3"),
	AudiosEnum.Planting: load("res://assets/sound/sfx/player/sfx_planting.mp3"),
	AudiosEnum.Death: load("res://assets/sound/sfx/player/sfx_player_death.mp3"),
	AudiosEnum.NormalAttack: load("res://assets/sound/sfx/player/sfx_player_normal_attack.mp3"),
	AudiosEnum.Parry: load("res://assets/sound/sfx/player/sfx_player_parry.mp3"),
	AudiosEnum.Dash: load("res://assets/sound/sfx/player/sfx_dash.mp3"),
	AudiosEnum.FootsptepGrass: load("res://assets/sound/sfx/player/sfx_footstep_grass.mp3"),
	AudiosEnum.PlayerHit: load("res://assets/sound/sfx/player/sfx_player_hit.mp3"),
	AudiosEnum.Crafting: load("res://assets/sound/sfx/player/sfx_crafting.mp3")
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
	if sfx_blocked: return AudioStreamPlaybackPolyphonic.INVALID_ID
	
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

func stop_all_sounds(except: Array[AudiosEnum] = [AudiosEnum.Death]) -> void:
	sfx_blocked = true
	for audio in playing.keys():
		if audio in except: continue
		for id in playing[audio]:
			if playback.is_stream_playing(id):
				playback.stop_stream(id)
		playing.erase(audio)

func resume_all_sounds() -> void:
	sfx_blocked = false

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
