
class_name DeathFade extends CanvasLayer
 
## Emitido quando o círculo termina de fechar
signal closed
 
@export var rect: ColorRect ## ColorRect em tela cheia com o ShaderMaterial
@export var duration: float = 1.5
@export var max_radius: float = 2.5 ## Raio com a tela toda visível
 
var _material: ShaderMaterial
var _tween: Tween
 
 
func _ready() -> void:
	_material = rect.material as ShaderMaterial
	_set_radius(max_radius)
	rect.visible = false
 

func close(target: Node2D, time: float = -1.0) -> void:
	var viewport: Viewport = get_viewport()
	# Posição do alvo na tela (considera a câmera), em coordenadas de 0 a 1
	var screen_pos: Vector2 = viewport.get_canvas_transform() * target.global_position
	_material.set_shader_parameter("center", screen_pos / viewport.get_visible_rect().size)

	rect.visible = true
	_animate(0.0, time if time >= 0.0 else duration)
	_tween.finished.connect(closed.emit)
	
func open(time: float = -1.0) -> void:
	_animate(max_radius, time if time >= 0.0 else duration)
	_tween.finished.connect(func() -> void: rect.visible = false)

func _animate(to: float, time: float) -> void:
	if _tween and _tween.is_valid(): _tween.kill()
 
	var from: float = _material.get_shader_parameter("radius")
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_method(_set_radius, from, to, time)
 
 
func _set_radius(value: float) -> void:
	_material.set_shader_parameter("radius", value)
