extends Node2D

@export var limite_derecho: int = 1457

func _ready() -> void:
	if get_parent() != get_tree().root:
		# Conservar el interior en el mapa sin activar sus interacciones.
		$HablarBruja.set_deferred("monitoring", false)
		$SalidaCasa.set_deferred("monitoring", false)
		return
	# La casa también está instanciada dentro del mapa: ajustar solo su cámara.
	var camara := get_node_or_null("CharacterBody2D/Camera2D") as Camera2D
	if camara:
		camara.limit_left = -503
		camara.limit_right = limite_derecho
		camara.make_current()
