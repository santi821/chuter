extends Control

# Precios: se pueden cambiar desde el Inspector
@export var precio_perdigones = 30
@export var precio_vida = 15
@export var precio_dash = 5
@export var precio_sandevistan = 1
@export var precio_JabonEnGel = 15
@export var precio_danoescopeta = 10

const NOMBRES = {"sandevistan": "Sandevistan +5 s", "vida": "Vida máxima +25", "perdigones": "Un perdigón más", "dash": "Recarga del dash -0.1 s", "jabonengel": "Recarga de la escopeta -0.1s", "danoescopeta": "daño de la escopeta + 5"}
const MAXIMOS = {"sandevistan": 10, "vida": 10, "perdigones": 10, "dash": 7, "jabonengel": 10, "danoescopeta": 50,}

var label_monedas = Label.new()
var botones = {}   # guarda el botón de cada mejora

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro = CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var caja = VBoxContainer.new()
	centro.add_child(caja)
	caja.add_child(label_monedas)

	for clave in NOMBRES:
		var boton = Button.new()
		boton.pressed.connect(comprar.bind(clave))
		caja.add_child(boton)
		botones[clave] = boton

	var seguir = Button.new()
	seguir.text = "Siguiente nivel"
	seguir.pressed.connect(siguiente_nivel)
	caja.add_child(seguir)
	actualizar()

# Devuelve cuánto cuesta cada mejora
func precio(clave):
	match clave:
		"perdigones":
			return precio_perdigones
		"vida":
			return precio_vida
		"dash":
			return precio_dash
		"sandevistan":
			return precio_sandevistan
		"jabonengel":
			return precio_JabonEnGel
		"danoescopeta":
			return precio_danoescopeta

func comprar(clave):
	Datos.monedas -= precio(clave)
	Datos.mejoras[clave] += 1
	actualizar()

# Refresca los textos y apaga lo que no se puede comprar
func actualizar():
	label_monedas.text = "Monedas: " + str(Datos.monedas)
	for clave in botones:
		var nivel = Datos.mejoras[clave]
		botones[clave].text = "%s  (nivel %d) - %d monedas" % [NOMBRES[clave], nivel, precio(clave)]
		botones[clave].disabled = Datos.monedas < precio(clave) or nivel >= MAXIMOS[clave]

func siguiente_nivel():
	Datos.niveles_superados += 1
	Datos.nivel_actual = min(Datos.nivel_actual + 1, Datos.NIVELES.size() - 1)
	get_tree().change_scene_to_file(Datos.NIVELES[Datos.nivel_actual])
