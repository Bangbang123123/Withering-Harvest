class_name Spike extends Area2D

@onready var hit_timer: Timer
@export var damage: float = 0.25

func _ready() -> void:
	hit_timer = Timer.new()
	hit_timer.wait_time = 0.25
	hit_timer.one_shot = false
	hit_timer.timeout.connect(_on_hit_timer_timeout)
	add_child(hit_timer)
	hit_timer.start()

func _process(_delta: float) -> void: pass
func _on_hit_timer_timeout() -> void:
	var bodies:Array[Node2D] = get_overlapping_bodies()
	
	for i in bodies:
		if i is Player:
			i.direct_hit(damage)
			GlobalAudioComponent.play_sound(GlobalAudioComponent.AudiosEnum.Spike)
			break

func hit() -> void: pass
