extends CharacterBody2D

var max_hear:int=2
var hearts : float = max_hear

const SPEED = 300.0
const JUMP_VELOCITY = -300.0
# La nueva hoja usa celdas de 512 px. Este ajuste iguala el cuerpo y la
# altura de los pies con la hoja original de 256 px, solo durante el golpe.
const FACTOR_ESCALA_GOLPE = 0.66
const DESPLAZAMIENTO_GOLPE = Vector2(3, -2)

var _atacando: bool = false

# Referencia al nodo de animación
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _escala_normal: Vector2 = animated_sprite.scale
@onready var _posicion_normal: Vector2 = animated_sprite.position

func _ready() -> void:
	# El interior también existe como referencia dentro del mapa. Su jugador
	# solo se activa cuando la casa se abre como escena independiente.
	var casa_incrustada := get_parent().scene_file_path == "res://scene/casa_interior.tscn" and get_parent().get_parent() != get_tree().root
	if casa_incrustada:
		process_mode = Node.PROCESS_MODE_DISABLED
		collision_layer = 0
		collision_mask = 0
		$Camera2D.enabled = false
		$CanvasLayer.hide()
		hide()
		return
	add_to_group("jugador")
	animated_sprite.animation_finished.connect(_al_finalizar_animacion)
	_restaurar_reposo()
	EstadoJuego.aplicar_aparicion(self)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_echo() or not evento.is_action_pressed("atacar"):
		return
	if _atacando or not is_in_group("jugador") or get_tree().paused:
		return
	if EstadoJuego.dialogo_activo or EstadoJuego.transicion_en_curso:
		return
	_iniciar_ataque()
	get_viewport().set_input_as_handled()


func _iniciar_ataque() -> void:
	var direccion := Input.get_axis("ui_left", "ui_right")
	if not is_zero_approx(direccion):
		animated_sprite.flip_h = direccion < 0.0
	_atacando = true
	velocity.x = 0.0
	animated_sprite.scale = _escala_normal * FACTOR_ESCALA_GOLPE
	var lado := -1.0 if animated_sprite.flip_h else 1.0
	animated_sprite.position = _posicion_normal + Vector2(DESPLAZAMIENTO_GOLPE.x * lado, DESPLAZAMIENTO_GOLPE.y)
	animated_sprite.play("golpear")
	animated_sprite.set_frame_and_progress(0, 0.0)


func _restaurar_reposo() -> void:
	animated_sprite.scale = _escala_normal
	animated_sprite.position = _posicion_normal
	animated_sprite.animation = &"caminar"
	animated_sprite.stop()


func _cancelar_ataque() -> void:
	if not _atacando:
		return
	_atacando = false
	_restaurar_reposo()


func _al_finalizar_animacion() -> void:
	if animated_sprite.animation == &"golpear":
		_cancelar_ataque()


func _physics_process(delta: float) -> void:
	if EstadoJuego.dialogo_activo or EstadoJuego.transicion_en_curso:
		_cancelar_ataque()
		velocity = Vector2.ZERO
		animated_sprite.stop()
		return
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if _atacando:
		# El golpe conserva su dirección y termina antes de volver a caminar.
		# La gravedad y move_and_slide siguen funcionando durante un golpe aéreo.
		velocity.x = 0.0
	else:
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = JUMP_VELOCITY
		var direction := Input.get_axis("ui_left", "ui_right")
		if direction:
			velocity.x = direction * SPEED
			animated_sprite.flip_h = direction < 0.0
			animated_sprite.play("caminar")
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			animated_sprite.stop()

	move_and_slide()
	
	global_position.x = clamp(global_position.x, -5700, 5700)
	global_position.y = clamp(global_position.y, -5900, 5900)


func _on_puertacasa_mouse_entered() -> void:
	pass # Replace with function body.


func _on_puertacasa_mouse_exited() -> void:
	pass # Replace with function body.
