extends Area2D

@export_enum("entrar_casa", "salir_casa", "entrar_goblin", "salir_goblin", "hablar_bruja", "recoger_flor") var accion: String = "hablar_bruja"
@export var mensaje: String = "F · Interactuar"


func _ready() -> void:
	add_to_group("interactuables")
	collision_layer = 0
	collision_mask = 1


func jugador_cercano() -> CharacterBody2D:
	if not monitoring or not is_visible_in_tree():
		return null
	for cuerpo in get_overlapping_bodies():
		if cuerpo is CharacterBody2D and cuerpo.is_in_group("jugador"):
			return cuerpo as CharacterBody2D
	return null


func centro_interaccion() -> Vector2:
	var colision := get_node_or_null("CollisionShape2D") as CollisionShape2D
	return colision.global_position if colision else global_position


func texto_interaccion() -> String:
	if accion == "entrar_goblin" and not EstadoJuego.mision_aceptada():
		return "F · Puerta sellada: primero habla con la bruja"
	if accion == "recoger_flor" and EstadoJuego.estado_mision != EstadoJuego.EstadoMision.ACEPTADA:
		return ""
	return mensaje


func interactuar() -> void:
	if jugador_cercano() == null or EstadoJuego.dialogo_activo or EstadoJuego.transicion_en_curso:
		return
	match accion:
		"entrar_casa":
			EstadoJuego.cambiar_escena("res://scene/casa_interior.tscn", Vector2(1220, 740))
		"salir_casa":
			EstadoJuego.cambiar_escena("res://scene/map.tscn", Vector2(350, 2600))
		"entrar_goblin":
			if not EstadoJuego.mision_aceptada():
				EstadoJuego.mostrar_aviso("Habla con la bruja y acepta la misión de la flor para abrir esta puerta.")
				return
			EstadoJuego.cambiar_escena("res://scene/bosque_goblin.tscn")
		"salir_goblin":
			EstadoJuego.cambiar_escena("res://scene/map.tscn", Vector2(-5450, 2600))
		"hablar_bruja":
			EstadoJuego.hablar_con_bruja()
		"recoger_flor":
			if EstadoJuego.recoger_flor():
				EstadoJuego.mostrar_aviso("Flor recogida. Regresa a la casa de la bruja para entregarla.")
