class_name DeathFade extends Node2D

signal closed

@export var rect: ColorRect
@export var duration: float = 1.5
@export var max_radius: float = 1.2

var fade_material: ShaderMaterial
var tween: Tween


func _ready() -> void:
	fade_material = rect.material as ShaderMaterial
	set_radius(max_radius)
	rect.visible = false
	set_process(false)

func _process(_delta: float) -> void:
	cover_screen()

func cover_screen() -> void:
	var viewport: Viewport = get_viewport()
	var canvas: Transform2D = viewport.get_canvas_transform()
	rect.size = viewport.get_visible_rect().size
	rect.global_position = canvas.affine_inverse() * Vector2.ZERO
	rect.scale = Vector2.ONE / (canvas.get_scale() * global_scale)

func close(target: Node2D, time: float = -1.0) -> void:
	cover_screen()
	set_process(true) # o ColorRect acompanha a câmera enquanto estiver visível

	var viewport: Viewport = get_viewport()
	# Posição do alvo na tela (considera a câmera), em coordenadas de 0 a 1
	var screen_pos: Vector2 = viewport.get_canvas_transform() * target.global_position
	fade_material.set_shader_parameter("center", screen_pos / viewport.get_visible_rect().size)

	rect.visible = true
	animate(0.0, time if time >= 0.0 else duration)
	tween.finished.connect(closed.emit)

func open(time: float = -1.0) -> void:
	animate(max_radius, time if time >= 0.0 else duration)
	tween.finished.connect(func() -> void:
		rect.visible = false
		set_process(false)
	)

func animate(to: float, time: float) -> void:
	if tween and tween.is_valid(): tween.kill()
 
	var from: float = fade_material.get_shader_parameter("radius")
	tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(set_radius, from, to, time)

func set_radius(value: float) -> void:
	fade_material.set_shader_parameter("radius", value)
