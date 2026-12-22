extends CanvasLayer

const TINTA := Color("13232b")
const BORDE := Color("a38653")
const TEXTO := Color("f2ead7")
const DORADO := Color("eac888")
const TURQUESA := Color("8cddd0")

var panel_mision: PanelContainer
var etiqueta_objetivo: Label
var panel_indicacion: PanelContainer
var etiqueta_indicacion: Label
var panel_aviso: PanelContainer
var etiqueta_aviso: Label
var panel_dialogo: PanelContainer
var texto_dialogo: Label
var progreso_dialogo: Label
var boton_principal: Button
var boton_cancelar: Button

var _lineas: Array[String] = []
var _pagina: int = 0
var _tipo_dialogo: String = ""
var _aviso_restante: float = 0.0
var _interaccion: Area2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_construir_interfaz()
	EstadoJuego.mision_actualizada.connect(_actualizar_objetivo)
	get_tree().scene_changed.connect(_al_cambiar_escena)
	_actualizar_objetivo()


func _estilo(fondo: Color = TINTA, borde: Color = BORDE) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = fondo
	estilo.border_color = borde
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(6)
	estilo.content_margin_left = 18
	estilo.content_margin_right = 18
	estilo.content_margin_top = 12
	estilo.content_margin_bottom = 12
	return estilo


func _etiqueta(texto: String, tamano: int = 18, color: Color = TEXTO) -> Label:
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.add_theme_font_size_override("font_size", tamano)
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return etiqueta


func _panel(nombre: String, raiz: Control) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = nombre
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _estilo())
	raiz.add_child(panel)
	return panel


func _construir_interfaz() -> void:
	var raiz := Control.new()
	raiz.name = "HUD"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	panel_mision = _panel("Mision", raiz)
	panel_mision.position = Vector2(18, 18)
	panel_mision.custom_minimum_size = Vector2(350, 84)
	var contenido_mision := VBoxContainer.new()
	contenido_mision.add_theme_constant_override("separation", 5)
	panel_mision.add_child(contenido_mision)
	contenido_mision.add_child(_etiqueta("AVALORIA  ·  LA FLOR DE LA BRUJA", 14, DORADO))
	etiqueta_objetivo = _etiqueta("")
	etiqueta_objetivo.custom_minimum_size.x = 314
	etiqueta_objetivo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contenido_mision.add_child(etiqueta_objetivo)
	contenido_mision.add_child(_etiqueta("Z / clic: espada    ·    F: interactuar", 13, TURQUESA))

	panel_indicacion = _panel("Indicacion", raiz)
	panel_indicacion.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel_indicacion.offset_left = -280
	panel_indicacion.offset_right = 280
	panel_indicacion.offset_top = -67
	panel_indicacion.offset_bottom = -20
	etiqueta_indicacion = _etiqueta("", 18, TURQUESA)
	etiqueta_indicacion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_indicacion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_indicacion.add_child(etiqueta_indicacion)

	panel_aviso = _panel("Aviso", raiz)
	panel_aviso.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel_aviso.offset_left = -320
	panel_aviso.offset_right = 320
	panel_aviso.offset_top = 125
	panel_aviso.offset_bottom = 195
	etiqueta_aviso = _etiqueta("")
	etiqueta_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_aviso.add_child(etiqueta_aviso)
	panel_aviso.hide()

	panel_dialogo = _panel("DialogoBruja", raiz)
	panel_dialogo.mouse_filter = Control.MOUSE_FILTER_STOP
	panel_dialogo.anchor_left = 0.07
	panel_dialogo.anchor_right = 0.93
	panel_dialogo.anchor_top = 1.0
	panel_dialogo.anchor_bottom = 1.0
	panel_dialogo.offset_top = -248
	panel_dialogo.offset_bottom = -24
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 10)
	panel_dialogo.add_child(columna)
	columna.add_child(_etiqueta("BRUJA DE AVALORIA", 21, DORADO))
	texto_dialogo = _etiqueta("", 20)
	texto_dialogo.name = "Texto"
	texto_dialogo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_dialogo.custom_minimum_size.y = 84
	texto_dialogo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(texto_dialogo)
	var pie := HBoxContainer.new()
	pie.add_theme_constant_override("separation", 12)
	columna.add_child(pie)
	progreso_dialogo = _etiqueta("", 14, TURQUESA)
	progreso_dialogo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pie.add_child(progreso_dialogo)
	boton_cancelar = Button.new()
	boton_cancelar.name = "Cancelar"
	boton_cancelar.text = "Ahora no · Esc"
	boton_cancelar.custom_minimum_size = Vector2(140, 42)
	boton_cancelar.add_theme_font_size_override("font_size", 16)
	boton_cancelar.pressed.connect(cerrar_dialogo)
	pie.add_child(boton_cancelar)
	boton_principal = Button.new()
	boton_principal.name = "Continuar"
	boton_principal.custom_minimum_size = Vector2(185, 42)
	boton_principal.add_theme_font_size_override("font_size", 16)
	boton_principal.add_theme_stylebox_override("normal", _estilo(Color("254a4b"), TURQUESA))
	boton_principal.add_theme_stylebox_override("hover", _estilo(Color("326261"), DORADO))
	boton_principal.add_theme_stylebox_override("focus", _estilo(Color("254a4b"), DORADO))
	boton_principal.pressed.connect(avanzar_dialogo)
	pie.add_child(boton_principal)
	panel_dialogo.hide()
	panel_mision.hide()
	panel_indicacion.hide()


func _process(delta: float) -> void:
	var en_juego := get_tree().current_scene is Node2D
	panel_mision.visible = en_juego and not get_tree().paused
	_aviso_restante = maxf(0.0, _aviso_restante - delta)
	panel_aviso.visible = en_juego and _aviso_restante > 0.0 and not EstadoJuego.dialogo_activo and not get_tree().paused
	_interaccion = null
	if en_juego and not EstadoJuego.dialogo_activo and not EstadoJuego.transicion_en_curso and not get_tree().paused:
		_interaccion = _buscar_interaccion()
	panel_indicacion.visible = is_instance_valid(_interaccion)
	if is_instance_valid(_interaccion):
		etiqueta_indicacion.text = _interaccion.texto_interaccion()


func _buscar_interaccion() -> Area2D:
	var mejor: Area2D = null
	var distancia_menor: float = INF
	for nodo in get_tree().get_nodes_in_group("interactuables"):
		var zona := nodo as Area2D
		if zona == null or not zona.has_method("jugador_cercano"):
			continue
		var jugador := zona.jugador_cercano() as CharacterBody2D
		if jugador == null or zona.texto_interaccion().is_empty():
			continue
		var distancia: float = jugador.global_position.distance_squared_to(zona.centro_interaccion())
		if distancia < distancia_menor:
			distancia_menor = distancia
			mejor = zona
	return mejor


func _unhandled_key_input(evento: InputEvent) -> void:
	if evento.is_echo() or get_tree().paused or EstadoJuego.transicion_en_curso:
		return
	if EstadoJuego.dialogo_activo:
		if evento.is_action_pressed("interactuar") or evento.is_action_pressed("ui_accept"):
			avanzar_dialogo()
			get_viewport().set_input_as_handled()
		elif evento.is_action_pressed("ui_cancel"):
			cerrar_dialogo()
			get_viewport().set_input_as_handled()
	elif evento.is_action_pressed("interactuar"):
		_interaccion = _buscar_interaccion()
		if is_instance_valid(_interaccion):
			_interaccion.interactuar()
			get_viewport().set_input_as_handled()


func abrir_dialogo_bruja() -> void:
	if EstadoJuego.dialogo_activo:
		return
	match EstadoJuego.estado_mision:
		EstadoJuego.EstadoMision.SIN_MISION:
			_tipo_dialogo = "oferta"
			_lineas.assign([
				"Traveler, Avaloria's mana is fading. I need an enchanted flower to finish a potion that will help the forest recover.",
				"The goblins took the last flower into their forest. Their sealed gate stands near the beginning of the woods.",
				"Will you bring the flower back to me? Accept my quest and I will give you the magic seal that opens the goblin gate."
			])
		EstadoJuego.EstadoMision.ACEPTADA:
			_tipo_dialogo = "recordatorio"
			_lineas.assign([
				"My seal will open the goblin gate. Explore their forest and look for the glowing flower at the far end of the path.",
				"Bring the flower back here when you find it. Your little drone will keep you company on the journey."
			])
		EstadoJuego.EstadoMision.FLOR_RECOGIDA:
			_tipo_dialogo = "entrega"
			_lineas.assign([
				"You found it! The flower is still glowing with the forest's mana. You and your drone have done well.",
				"Give me the flower and I can finish the potion. Avaloria's forest will have a chance to recover."
			])
		EstadoJuego.EstadoMision.COMPLETADA:
			_tipo_dialogo = "completada"
			_lineas.assign([
				"Thank you, traveler. The potion is ready, and the forest can recover its mana.",
				"You and your faithful drone are always welcome in my home. May your next journey be a safe one."
			])
	_pagina = 0
	EstadoJuego.dialogo_activo = true
	panel_dialogo.show()
	panel_indicacion.hide()
	_actualizar_dialogo()
	boton_principal.grab_focus()


func _actualizar_dialogo() -> void:
	texto_dialogo.text = _lineas[_pagina]
	var ultima := _pagina == _lineas.size() - 1
	var accion := "Continuar"
	if ultima:
		match _tipo_dialogo:
			"oferta": accion = "Aceptar misión"
			"entrega": accion = "Entregar flor"
			_: accion = "Cerrar"
	boton_principal.text = accion + " · F"
	boton_cancelar.visible = _tipo_dialogo == "oferta" or _tipo_dialogo == "entrega"
	boton_cancelar.text = "Ahora no · Esc"
	progreso_dialogo.text = "%d / %d   ·   F para continuar" % [_pagina + 1, _lineas.size()]


func avanzar_dialogo() -> void:
	if not EstadoJuego.dialogo_activo:
		return
	if _pagina < _lineas.size() - 1:
		_pagina += 1
		_actualizar_dialogo()
		return
	var tipo := _tipo_dialogo
	cerrar_dialogo()
	if tipo == "oferta" and EstadoJuego.aceptar_mision():
		mostrar_aviso("Misión aceptada. Ya puedes abrir la puerta del bosque goblin con F.")
	elif tipo == "entrega" and EstadoJuego.entregar_flor():
		mostrar_aviso("Misión completada. La bruja recibió la flor. ¡Gracias por ayudar a Avaloria!")


func cerrar_dialogo() -> void:
	EstadoJuego.dialogo_activo = false
	_tipo_dialogo = ""
	_lineas.clear()
	if is_instance_valid(panel_dialogo):
		panel_dialogo.hide()
		boton_principal.release_focus()
		boton_cancelar.release_focus()


func mostrar_aviso(texto: String) -> void:
	etiqueta_aviso.text = texto
	_aviso_restante = 4.5


func _actualizar_objetivo() -> void:
	etiqueta_objetivo.text = EstadoJuego.objetivo_actual()


func _al_cambiar_escena() -> void:
	_interaccion = null
	cerrar_dialogo()
	_actualizar_objetivo()
