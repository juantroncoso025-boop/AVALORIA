@tool
extends Node2D

@export_enum("arbol", "arbusto", "roca", "totem", "antorcha", "flor", "suelo") var tipo: String = "arbol"
@export var variante: int = 0
@export var color_follaje: Color = Color("22493f")
@export var textura_suelo: Texture2D
@export var tamano_suelo: Vector2i = Vector2i(3200, 224)

var _tiempo: float = 0.0
var _desde_dibujo: float = 0.0

func _ready() -> void:
	set_process(tipo == "antorcha" or tipo == "flor")
	queue_redraw()

func _process(delta: float) -> void:
	_tiempo += delta
	_desde_dibujo += delta
	if _desde_dibujo >= 0.08:
		_desde_dibujo = 0.0
		queue_redraw()

func _draw() -> void:
	match tipo:
		"arbol":
			_dibujar_arbol()
		"arbusto":
			_dibujar_arbusto()
		"roca":
			_dibujar_roca()
		"totem":
			_dibujar_totem()
		"antorcha":
			_dibujar_antorcha()
		"flor":
			_dibujar_flor()
		"suelo":
			_dibujar_suelo()

func _dibujar_suelo() -> void:
	if textura_suelo == null:
		return
	# Repetir regiones del tileset explícitamente evita sangrado del atlas.
	for y in range(0, tamano_suelo.y, 32):
		var region := Rect2(16, 32, 16, 16) if y == 0 else Rect2(64, 48, 16, 16)
		var tono := Color.WHITE if y == 0 else Color(0.65, 0.70, 0.70, 1.0)
		for x in range(0, tamano_suelo.x, 32):
			draw_texture_rect_region(textura_suelo, Rect2(x, y, 32, 32), region, tono)

func _poligono(puntos: Array, color: Color) -> void:
	var vertices := PackedVector2Array()
	for punto in puntos:
		vertices.append(punto)
	draw_colored_polygon(vertices, color)

func _dibujar_arbol() -> void:
	var tronco := Color("243b32")
	var corteza := Color("456047")
	draw_rect(Rect2(-15, -210, 30, 210), tronco)
	draw_rect(Rect2(-4, -202, 8, 202), corteza)
	draw_rect(Rect2(-25, -8, 50, 8), tronco)
	for indice in range(4):
		var nivel := -300.0 + indice * 52.0
		var mitad := 42.0 + indice * 23.0
		_poligono([
			Vector2(-4, nivel - 30), Vector2(7, nivel - 30),
			Vector2(7, nivel - 12), Vector2(mitad * 0.45, nivel + 18),
			Vector2(mitad * 0.45, nivel + 28), Vector2(mitad * 0.72, nivel + 44),
			Vector2(mitad * 0.72, nivel + 56), Vector2(mitad, nivel + 72),
			Vector2(mitad, nivel + 80), Vector2(-mitad, nivel + 80),
			Vector2(-mitad, nivel + 72), Vector2(-mitad * 0.72, nivel + 56),
			Vector2(-mitad * 0.72, nivel + 44), Vector2(-mitad * 0.45, nivel + 28),
			Vector2(-mitad * 0.45, nivel + 18), Vector2(-4, nivel - 12)
		], color_follaje)
		_poligono([
			Vector2(-4, nivel - 20), Vector2(-4, nivel + 68),
			Vector2(-mitad + 12, nivel + 68), Vector2(-mitad * 0.58, nivel + 42),
			Vector2(-mitad * 0.58, nivel + 30), Vector2(-mitad * 0.30, nivel + 15)
		], color_follaje.lightened(0.12))
		for mota in range(3):
			var x := -mitad * 0.35 + mota * 20.0
			draw_rect(Rect2(x, nivel + 51 + (mota % 2) * 9, 10, 5), color_follaje.lightened(0.20))

func _dibujar_arbusto() -> void:
	draw_rect(Rect2(-43, -18, 86, 18), color_follaje.darkened(0.25))
	draw_rect(Rect2(-35, -32, 33, 24), color_follaje)
	draw_rect(Rect2(-12, -44, 32, 36), color_follaje)
	draw_rect(Rect2(16, -29, 24, 21), color_follaje)
	draw_rect(Rect2(-31, -30, 15, 5), color_follaje.lightened(0.20))
	draw_rect(Rect2(-7, -41, 14, 5), color_follaje.lightened(0.20))
	if variante % 2 == 1:
		for punto in [Vector2(-19, -21), Vector2(11, -30), Vector2(26, -15)]:
			draw_rect(Rect2(punto, Vector2(4, 4)), Color("f0ba6b"))

func _dibujar_roca() -> void:
	_poligono([Vector2(-35, 0), Vector2(-35, -12), Vector2(-23, -12), Vector2(-23, -29), Vector2(9, -29), Vector2(9, -21), Vector2(25, -21), Vector2(35, -8), Vector2(35, 0)], Color("384c4a"))
	_poligono([Vector2(-23, -15), Vector2(-23, -29), Vector2(9, -29), Vector2(9, -21), Vector2(25, -21), Vector2(25, -15)], Color("64766a"))
	draw_rect(Rect2(-28, -7, 21, 4), Color("6b8b55"))

func _dibujar_totem() -> void:
	# Emblema goblin decorativo: no es un enemigo ni bloquea el camino.
	draw_rect(Rect2(-9, -91, 18, 91), Color("4b372d"))
	draw_rect(Rect2(-5, -91, 5, 91), Color("82623f"))
	draw_rect(Rect2(-27, -85, 54, 42), Color("223a2b"))
	draw_rect(Rect2(-23, -81, 46, 32), Color("6a8c45"))
	_poligono([Vector2(-23, -78), Vector2(-47, -88), Vector2(-37, -65), Vector2(-23, -61)], Color("6a8c45"))
	_poligono([Vector2(23, -78), Vector2(47, -88), Vector2(37, -65), Vector2(23, -61)], Color("6a8c45"))
	draw_rect(Rect2(-18, -72, 11, 8), Color("1d2822"))
	draw_rect(Rect2(7, -72, 11, 8), Color("1d2822"))
	draw_rect(Rect2(-15, -70, 5, 4), Color("f7d27d"))
	draw_rect(Rect2(10, -70, 5, 4), Color("f7d27d"))
	draw_rect(Rect2(-4, -64, 8, 8), Color("456137"))
	draw_rect(Rect2(-15, -52, 30, 4), Color("263a25"))
	draw_rect(Rect2(-13, -53, 4, 9), Color("ede1b8"))
	draw_rect(Rect2(9, -53, 4, 9), Color("ede1b8"))
	draw_rect(Rect2(-18, -30, 36, 5), Color("aa8a54"))

func _dibujar_antorcha() -> void:
	draw_rect(Rect2(-5, -45, 10, 45), Color("5d4432"))
	draw_rect(Rect2(-10, -45, 20, 6), Color("947346"))
	var alto := 13.0 + float(int(_tiempo * 9.0 + variante) % 3) * 3.0
	draw_rect(Rect2(-12, -45 - alto, 24, alto + 4), Color("c8733d"))
	draw_rect(Rect2(-7, -44 - alto, 14, alto), Color("f2b85b"))
	draw_rect(Rect2(-3, -42 - alto * 0.6, 6, alto * 0.6), Color("ffe8a0"))
	draw_rect(Rect2(-1, -62 - alto, 3, 3), Color("ffe8a0"))

func _dibujar_flor() -> void:
	var pulso := 0.8 + sin(_tiempo * 2.5) * 0.2
	draw_circle(Vector2(0, -42), 31, Color(0.33, 0.95, 0.84, 0.09 * pulso))
	draw_circle(Vector2(0, -42), 22, Color(0.43, 1.0, 0.89, 0.12 * pulso))
	draw_rect(Rect2(-2, -39, 4, 39), Color("4c9d6b"))
	_poligono([Vector2(-2, -13), Vector2(-17, -24), Vector2(-17, -12), Vector2(-2, -6)], Color("74be72"))
	_poligono([Vector2(2, -20), Vector2(17, -31), Vector2(17, -19), Vector2(2, -13)], Color("4c9d6b"))
	var sombra := Color("338c97")
	var petalo := Color("a0f0d9")
	for centro in [Vector2(-13, -42), Vector2(13, -42), Vector2(0, -55), Vector2(0, -29)]:
		draw_rect(Rect2(centro - Vector2(8, 8), Vector2(16, 16)), sombra)
		draw_rect(Rect2(centro - Vector2(6, 6), Vector2(12, 12)), petalo)
	draw_rect(Rect2(-7, -49, 14, 14), Color("e2c665"))
	draw_rect(Rect2(-4, -46, 8, 8), Color("fff2b5"))
	for indice in range(4):
		var angulo := _tiempo * 0.6 + float(indice) * PI * 0.5
		var punto := Vector2(cos(angulo) * 27.0, -43.0 + sin(angulo) * 24.0).round()
		draw_rect(Rect2(punto, Vector2(3, 3)), Color(0.85, 1.0, 0.78, 0.8))
