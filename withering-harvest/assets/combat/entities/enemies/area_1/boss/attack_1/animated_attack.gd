class_name AnimatedProjectile extends Projectile

@export var animation:AnimationPlayer

func _ready() -> void:
	set_deferred("monitorable", false)
	life_time = animation.get_animation(&"default").length
	animation.play(&"default")

func activate() -> void:
	set_deferred("monitorable",true)

func hit() -> void:
	set_deferred("monitorable", false)

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	queue_free()
