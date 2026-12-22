extends Node2D

const ANCHO_BOSQUE := 3200
const ALTO_BOSQUE := 720

@onready var flor_mision: Area2D = $FlorMision

func _ready() -> void:
	# La escena conserva el mismo bloqueo aunque se ejecute directamente con F6.
	if not EstadoJuego.mision_aceptada():
		EstadoJuego.cambiar_escena.call_deferred("res://scene/map.tscn", Vector2(-5450, 2600))
		return

	var camara: Camera2D = $CharacterBody2D/Camera2D
	camara.limit_left = 0
	camara.limit_right = ANCHO_BOSQUE
	camara.limit_top = 0
	camara.limit_bottom = ALTO_BOSQUE
	camara.make_current()
	camara.reset_smoothing()

	EstadoJuego.mision_actualizada.connect(actualizar_flor)
	actualizar_flor()

func actualizar_flor(_estado = null) -> void:
	var pendiente: bool = EstadoJuego.estado_mision == EstadoJuego.EstadoMision.ACEPTADA
	flor_mision.visible = pendiente
	flor_mision.set_deferred("monitoring", pendiente)
	flor_mision.get_node("CollisionShape2D").set_deferred("disabled", not pendiente)
	$Santuario/FlorRecogida.visible = not pendiente
