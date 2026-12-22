extends Area2D

# Referencias a los nodos visuales y de interfaz usando nombres únicos (%)
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ventana_pregunta: Control = $CanvasLayer/Control 
@onready var label_pregunta: Label = %Label
@onready var btn_correcto: Button = %ButtonCorrecto
@onready var btn_incorrecto: Button = %ButtonIncorrecto

func _ready() -> void:
	if EstadoJuego.troll_superado:
		queue_free()
		return
	# 1. Reproduce la animación de espera del troll al iniciar
	animated_sprite.play("troll_q")
	
	# 2. Asegurarse de que la ventana de preguntas comience oculta
	ventana_pregunta.visible = false
	
	# 3. Conectar los botones a sus funciones
	btn_correcto.pressed.connect(_on_respuesta_correcta)
	btn_incorrecto.pressed.connect(_on_respuesta_incorrecta)

# Cuando el jugador cruza el área del puente
func _on_body_entered(body: Node2D) -> void:
	if EstadoJuego.troll_superado:
		return
	if body.is_in_group("jugador"):
		ventana_pregunta.visible = true  # Muestra la ventana de la pregunta
		get_tree().paused = true        # Pausa el juego
		print("¡Ventana de pregunta activada!")

# Si el jugador acierta la pregunta
func _on_respuesta_correcta() -> void:
	if EstadoJuego.troll_superado:
		return
	EstadoJuego.troll_superado = true
	set_deferred("monitoring", false)
	# 1. Cambia el texto del Label y oculta los botones
	label_pregunta.text = "¡Buena respuesta!"
	btn_correcto.visible = false
	btn_incorrecto.visible = false
	
	# 2. Reanuda el juego para que la animación pueda reproducirse
	get_tree().paused = false 
	
	# 3. Ejecuta la animación de desaparición del troll
	animated_sprite.play("desaparecer")
	
	# 4. Espera a que termine la animación, oculta la ventana y borra al troll
	await animated_sprite.animation_finished
	ventana_pregunta.visible = false
	queue_free()

# Si el jugador se equivoca
func _on_respuesta_incorrecta() -> void:
	ventana_pregunta.visible = false
	get_tree().paused = false
	print("¡Respuesta incorrecta! Intenta de nuevo.")
