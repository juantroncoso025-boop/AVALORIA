extends Node

signal mision_actualizada

enum EstadoMision { SIN_MISION, ACEPTADA, FLOR_RECOGIDA, COMPLETADA }

var estado_mision: EstadoMision = EstadoMision.SIN_MISION
var dialogo_activo: bool = false
var transicion_en_curso: bool = false
var troll_superado: bool = false
var interfaz: CanvasLayer

var _escena_destino: String = ""
var _posicion_aparicion: Vector2 = Vector2.INF


func _ready() -> void:
	# Se conserva la acción antigua del proyecto y se añade una sin espacio final.
	if not InputMap.has_action("interactuar"):
		InputMap.add_action("interactuar")
		var tecla := InputEventKey.new()
		tecla.physical_keycode = KEY_F
		InputMap.action_add_event("interactuar", tecla)
	var escena_interfaz := load("res://scene/interfaz_mision.tscn") as PackedScene
	interfaz = escena_interfaz.instantiate() as CanvasLayer
	add_child(interfaz)


func reiniciar_partida() -> void:
	estado_mision = EstadoMision.SIN_MISION
	dialogo_activo = false
	transicion_en_curso = false
	troll_superado = false
	_escena_destino = ""
	_posicion_aparicion = Vector2.INF
	get_tree().paused = false
	if is_instance_valid(interfaz):
		interfaz.cerrar_dialogo()
	mision_actualizada.emit()


func mision_aceptada() -> bool:
	return estado_mision != EstadoMision.SIN_MISION


func aceptar_mision() -> bool:
	if estado_mision != EstadoMision.SIN_MISION:
		return false
	estado_mision = EstadoMision.ACEPTADA
	mision_actualizada.emit()
	return true


func recoger_flor() -> bool:
	if estado_mision != EstadoMision.ACEPTADA:
		return false
	estado_mision = EstadoMision.FLOR_RECOGIDA
	mision_actualizada.emit()
	return true


func entregar_flor() -> bool:
	if estado_mision != EstadoMision.FLOR_RECOGIDA:
		return false
	estado_mision = EstadoMision.COMPLETADA
	mision_actualizada.emit()
	return true


func objetivo_actual() -> String:
	match estado_mision:
		EstadoMision.SIN_MISION:
			return "Habla con la bruja en su casa."
		EstadoMision.ACEPTADA:
			return "Entra al bosque goblin y encuentra la flor."
		EstadoMision.FLOR_RECOGIDA:
			return "Regresa a la casa y entrega la flor a la bruja."
		EstadoMision.COMPLETADA:
			return "Misión completada: entregaste la flor."
	return ""


func mostrar_aviso(texto: String) -> void:
	if is_instance_valid(interfaz):
		interfaz.mostrar_aviso(texto)


func hablar_con_bruja() -> void:
	if not transicion_en_curso and is_instance_valid(interfaz):
		interfaz.abrir_dialogo_bruja()


func cambiar_escena(ruta: String, posicion: Vector2 = Vector2.INF) -> void:
	if transicion_en_curso:
		return
	transicion_en_curso = true
	_escena_destino = ruta
	_posicion_aparicion = posicion
	if is_instance_valid(interfaz):
		interfaz.cerrar_dialogo()
	_cambiar_escena_diferido.call_deferred(ruta)


func _cambiar_escena_diferido(ruta: String) -> void:
	var resultado := get_tree().change_scene_to_file(ruta)
	if resultado != OK:
		transicion_en_curso = false
		_escena_destino = ""
		_posicion_aparicion = Vector2.INF
		mostrar_aviso("No se pudo abrir la escena. Inténtalo de nuevo.")
		push_error("No se pudo cargar %s (error %s)." % [ruta, resultado])
		return
	await get_tree().scene_changed
	transicion_en_curso = false


func aplicar_aparicion(jugador: CharacterBody2D) -> void:
	if jugador.get_parent().scene_file_path != _escena_destino:
		return
	if _posicion_aparicion.is_finite():
		jugador.global_position = _posicion_aparicion
		jugador.velocity = Vector2.ZERO
		var camara := jugador.get_node_or_null("Camera2D") as Camera2D
		if camara:
			camara.reset_smoothing()
			camara.force_update_scroll()
	_escena_destino = ""
	_posicion_aparicion = Vector2.INF
