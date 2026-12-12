class_name MusicController extends Node

const DEFAULT_FADE: float = 2.0
const SILENT_DB: float = -80.0
enum AreaEnum {
	Farm,
	Combat,
	Boss,
	Empty
}

enum EventEnum {
	Death,
	Credits
}

var packs: Dictionary[AreaEnum, Array] = {
	AreaEnum.Farm: [
		load("res://assets/sound/musics/Autumn.mp3"),
		load("res://assets/sound/musics/Quiet Place.mp3"),
	],
	AreaEnum.Combat: [
		load("res://assets/sound/musics/Sirens.mp3"),
		load("res://assets/sound/musics/Wild Feelings.mp3"),
	],
	AreaEnum.Boss: [
		load("res://assets/sound/musics/Overgrowth.mp3")
	]
}

var events: Dictionary[EventEnum, AudioStream] = {
	EventEnum.Death: load("res://assets/sound/musics/Cruel World.mp3"),
	EventEnum.Credits: load("res://assets/sound/musics/Withering Harvest.mp3"),
}

var shuffle: bool = true ## true deixa a ordem aleatória, sem repetir a mesma em seguida
var music_volume_db: float = 0.0
var current_area: AreaEnum = AreaEnum.Empty

var playlist: Array = []
var track_index: int = -1
var event_playing: bool = false
var resume_area: AreaEnum = AreaEnum.Empty

var players: Array[AudioStreamPlayer] = []
var current: AudioStreamPlayer
var tweens: Dictionary = {}


func _ready() -> void:
	for i in range(2):
		var player := AudioStreamPlayer.new()
		add_child(player)
		player.finished.connect(on_finished.bind(player))
		players.append(player)
	current = players[0]


func set_area(area: AreaEnum, fade: float = DEFAULT_FADE) -> void:
	assert(packs.has(area), "No music pack for area ")
	if area == current_area and !event_playing: return

	current_area = area
	event_playing = false
	playlist = packs[area]
	track_index = -1
	play_next(fade)


## Toca uma música de evento por cima do ambiente.
## Se resume = true, ao terminar volta para a música da área.
func play_event(event: EventEnum, resume: bool = true, fade: float = 4) -> void:
	assert(events.has(event), "No music event ")
	resume_area = current_area if resume else AreaEnum.Empty
	event_playing = true
	crossfade_to(events[event], fade)


func stop_music(fade: float = DEFAULT_FADE) -> void:
	current_area = AreaEnum.Empty
	resume_area = AreaEnum.Empty
	event_playing = false
	playlist = []
	_fade(current, SILENT_DB, fade, true)


func play_next(fade: float) -> void:
	if playlist.is_empty(): return
	track_index = _get_index()
	crossfade_to(playlist[track_index], fade)


func _get_index() -> int:
	if playlist.size() == 1: return 0
	if shuffle:
		var index: int = track_index
		while index == track_index:
			index = randi() % playlist.size()
		return index
	return (track_index + 1) % playlist.size()


# Só reage ao fim natural da música que está valendo (a antiga, em fade-out, é ignorada)
func on_finished(player: AudioStreamPlayer) -> void:
	if player != current: return

	if event_playing:
		if resume_area != AreaEnum.Empty:
			set_area(resume_area) # _event_playing ainda é true, então não retorna cedo
		else:
			event_playing = false
		return

	play_next(0.1)


func crossfade_to(stream: AudioStream, fade: float) -> void:
	var old: AudioStreamPlayer = current
	current = players[1] if old == players[0] else players[0]

	current.stream = stream
	current.volume_db = SILENT_DB if fade > 0.0 else music_volume_db
	current.play()
	_fade(current, music_volume_db, fade)

	if old.playing:
		_fade(old, SILENT_DB, fade, true)


func _fade(player: AudioStreamPlayer, target_db: float, duration: float, stop_after: bool = false) -> void:
	var old_tween: Tween = tweens.get(player)
	if old_tween and old_tween.is_valid(): old_tween.kill()

	if duration <= 0.0:
		player.volume_db = target_db
		if stop_after: player.stop()
		return

	var tween: Tween = create_tween()
	tweens[player] = tween
	tween.tween_property(player, "volume_db", target_db, duration)
	if stop_after: tween.tween_callback(player.stop)
