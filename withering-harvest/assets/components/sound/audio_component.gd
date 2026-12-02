class_name AudioComponent extends Node

@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var playback: AudioStreamPlaybackPolyphonic

func _ready() -> void:
	audio_player.stream = AudioStreamPolyphonic.new()
	audio_player.stream.polyphony = 16
	audio_player.play()
	playback = audio_player.get_stream_playback()

func play_sound(audio:AudioStream) -> void:
	playback.play_stream(audio)

func stop_sound() -> void:
	audio_player.stop()
