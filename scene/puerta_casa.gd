extends "res://scrips/interaccion.gd"

@onready var indicador_f: Label = %AvisoPuerta

var jugador_cerca: bool = false

func _ready() -> void:
	accion = "entrar_casa"
	mensaje = "F · Entrar a la casa de la bruja"
	super._ready()
	indicador_f.visible = false

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	jugador_cerca = true
	# La interfaz común muestra el aviso de F para todas las puertas.
	indicador_f.visible = false

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	jugador_cerca = false
	indicador_f.visible = false
