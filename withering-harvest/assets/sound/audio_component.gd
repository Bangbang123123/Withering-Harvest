class_name AudioComponent extends Node

var audio_player: AudioStreamPlayer
var playback: AudioStreamPlaybackPolyphonic

@export var audios:Dictionary[String,AudioStream] = {
	# SFX
	# Enemies
	"CrystalBossSpawn" = load("res://assets/sound/sfx/enemies/sfx_crystal_boss_spawn.mp3"),
	"GolemBossGroundPunch" = load("res://assets/sound/sfx/enemies/sfx_golem_boss_ground_punch.mp3"),

	# Items
	"WateringcanFilling" = load("res://assets/sound/sfx/items/sfx_wateringcan_filling.mp3"),
	"WateringcanWatering" = load("res://assets/sound/sfx/items/sfx_wateringcan_watering.mp3"),

	# Player
	"Harvest" = load("res://assets/sound/sfx/player/sfx_harvest.mp3"),
	"Planting" = load("res://assets/sound/sfx/player/sfx_planting.mp3"),
	"Death" = load("res://assets/sound/sfx/player/sfx_player_death.mp3"),
	"NormalAttack" = load("res://assets/sound/sfx/player/sfx_player_normal_attack.mp3"),
	"Parry" = load("res://assets/sound/sfx/player/sfx_player_parry.mp3"),

	# Musics
	"Autumn" = load("res://assets/sound/musics/Autumn.mp3"),
	"Cruel" = load("res://assets/sound/musics/Cruel World.mp3"),
	"Overgrowth" = load("res://assets/sound/musics/Overgrowth.mp3"),
	"QuietPlace" = load("res://assets/sound/musics/Quiet Place.mp3"),
	"Sirens" = load("res://assets/sound/musics/Sirens.mp3"),
	"WildFeelings" = load("res://assets/sound/musics/Wild Feelings.mp3"),
	"WitheringHarvest" = load("res://assets/sound/musics/Withering Harvest.mp3"),
}

func _ready() -> void:
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	
	var stream := AudioStreamPolyphonic.new()
	stream.polyphony = 16
	audio_player.stream = stream
	audio_player.play()
	
	playback = audio_player.get_stream_playback()

func play_sound(audio:String) -> void:
	playback.play_stream(audios[audio])

func stop_sound() -> void:
	audio_player.stop()
