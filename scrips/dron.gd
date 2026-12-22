extends Node2D

## Compañero visual del jugador. No tiene colisiones ni consume controles.
@export var distancia_horizontal: float = 44.0
@export var altura: float = 78.0
@export var velocidad_seguimiento: float = 9.0
@export var amplitud_flotacion: float = 3.0

const CONTORNO := Color("182830")
const METAL_OSCURO := Color("35474b")
const LATON := Color("ad8347")
const LATON_CLARO := Color("e9c77e")
const LUZ := Color("67ecda")
const LUZ_CLARA := Color("c7fff0")

var _jugador: Node2D
var _sprite_jugador: AnimatedSprite2D
var _tiempo: float = 0.0
var _mira_izquierda: bool = false


func _ready() -> void:
	_jugador = get_parent() as Node2D
	if _jugador == null:
		set_process(false)
		return
	_sprite_jugador = _jugador.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	set_as_top_level(true)
	# Mismo plano que el jugador: los dibujos opacos del mapa no lo tapan.
	z_index = 0
	show_behind_parent = true
	_actualizar_direccion()
	global_position = _posicion_objetivo()
	queue_redraw()


func _process(delta: float) -> void:
	if not is_instance_valid(_jugador):
		return
	_tiempo += delta
	_actualizar_direccion()
	var objetivo := _posicion_objetivo()
	# Si el jugador reaparece o cambia de lugar, el compañero llega con él.
	if global_position.distance_squared_to(objetivo) > 57600.0:
		global_position = objetivo
	else:
		global_position = global_position.lerp(objetivo, 1.0 - exp(-velocidad_seguimiento * delta))
	queue_redraw()


func _actualizar_direccion() -> void:
	if is_instance_valid(_sprite_jugador):
		_mira_izquierda = _sprite_jugador.flip_h


func _posicion_objetivo() -> Vector2:
	var lado := 1.0 if _mira_izquierda else -1.0
	return _jugador.global_position + Vector2(
		distancia_horizontal * lado,
		-altura + sin(_tiempo * 3.4) * amplitud_flotacion
	)


func _draw() -> void:
	var espejo := Vector2(-1.0, 1.0) if _mira_izquierda else Vector2.ONE
	draw_set_transform(Vector2.ZERO, 0.0, espejo)

	# Brazos, motores y hélices: silueta de 36 píxeles de ancho.
	draw_rect(Rect2(-15, -9, 30, 4), CONTORNO)
	draw_rect(Rect2(-14, -8, 28, 2), LATON)
	for centro in [-12.0, 12.0]:
		draw_rect(Rect2(centro - 3.0, -13, 6, 6), CONTORNO)
		draw_rect(Rect2(centro - 2.0, -12, 4, 3), METAL_OSCURO)
		var fase := int(_tiempo * 24.0) % 4
		var ancho := 6.0 if fase % 2 == 0 else 3.0
		draw_rect(Rect2(centro - ancho, -15, ancho * 2.0, 2), CONTORNO)
		draw_rect(Rect2(centro - ancho + 1.0, -15, ancho * 2.0 - 2.0, 1), LATON_CLARO)
		if fase % 2 != 0:
			draw_rect(Rect2(centro - 1.0, -17, 2, 5), LATON)

	# Carcasa escalonada, cristal de maná y lente frontal.
	draw_rect(Rect2(-8, -8, 16, 2), CONTORNO)
	draw_rect(Rect2(-10, -6, 20, 12), CONTORNO)
	draw_rect(Rect2(-7, 6, 14, 2), CONTORNO)
	draw_rect(Rect2(-8, -5, 16, 9), LATON)
	draw_rect(Rect2(-6, -6, 12, 2), LATON_CLARO)
	draw_rect(Rect2(-8, 3, 16, 2), METAL_OSCURO)
	draw_rect(Rect2(-7, -3, 4, 5), METAL_OSCURO)
	draw_rect(Rect2(-6, -2, 2, 3), LUZ)
	draw_rect(Rect2(0, -4, 9, 6), CONTORNO)
	if fmod(_tiempo + 1.0, 5.5) > 0.15:
		draw_rect(Rect2(2, -3, 5, 4), LUZ)
		draw_rect(Rect2(5, -3, 2, 2), LUZ_CLARA)
	else:
		draw_rect(Rect2(2, -1, 5, 1), LUZ)
	draw_rect(Rect2(-5, 5, 2, 3), LATON_CLARO)
	draw_rect(Rect2(4, 5, 2, 3), LATON_CLARO)

	# Un pequeño impulso turquesa acompaña la flotación.
	var impulso := 2.0 if int(_tiempo * 8.0) % 2 == 0 else 3.0
	draw_rect(Rect2(-2, 7, 4, impulso), LUZ)
	draw_rect(Rect2(-1, 7, 2, 1), LUZ_CLARA)
	draw_set_transform(Vector2.ZERO)
