class_name AnimationManager extends Node

@export var sprite:Sprite2D
@export var animations:Dictionary[String,AnimationData]
@export var parent_node:Node
var current_animation:AnimationData = null
var current_frame:float = 0
var running:bool = false


func run_animation(anim_name:String):
	if animations.has(anim_name):
		current_animation = animations[anim_name]
		current_frame = current_animation.first_frame
		running = true

func _process(delta: float) -> void:
	if running and current_animation != null:
		if current_frame > current_animation.last_frame:
			if current_animation.loop:
				current_frame = current_animation.first_frame
			else:
				running = false
				current_animation = null
		else:
			current_frame += current_animation.fps * delta
			if int(current_frame) < int(current_frame + current_animation.fps * delta) and current_animation.keyframes.has(int(current_frame)):
				Callable(parent_node, current_animation.keyframes[int(current_frame)]).call()
		sprite.frame = int(current_frame)
