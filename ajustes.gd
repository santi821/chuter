extends Control

const RESOLUCIONES = [
	Vector2i(800, 600),
	Vector2i(1024, 768),
	Vector2i(1152, 648),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]

@onready var opcion_resolucion = find_child("OpcionResolucion", true, false)
@onready var slider_volumen = find_child("SliderVolumen", true, false)
@onready var pantalla_completa = find_child("PantallaCompleta", true, false)
@onready var boton_aplicar = find_child("BotonAplicar", true, false)
@onready var boton_volver = find_child("BotonVolver", true, false)
@onready var carlos = find_child("carlos", true, false)
func _ready():
	print_tree_pretty()

	for r in RESOLUCIONES:
		opcion_resolucion.add_item(str(r.x) + " x " + str(r.y))

	var indice = RESOLUCIONES.find(DisplayServer.window_get_size())
	if indice != -1:
		opcion_resolucion.select(indice)
	slider_volumen.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	pantalla_completa.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

	slider_volumen.value_changed.connect(al_cambiar_volumen)
	carlos.pressed.connect(carlos2)
	boton_aplicar.pressed.connect(aplicar_cambios)
	if boton_volver:
		boton_volver.pressed.connect(volver)

func al_cambiar_volumen(valor):
	AudioServer.set_bus_volume_db(0, linear_to_db(valor))
	AudioServer.set_bus_mute(0, valor == 0)

func aplicar_cambios():
	if opcion_resolucion.selected != -1:
		var tamano = RESOLUCIONES[opcion_resolucion.selected]
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(tamano)
		var pantalla = DisplayServer.screen_get_size()
		DisplayServer.window_set_position((pantalla - tamano) / 2)

	if pantalla_completa.button_pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
func carlos2():
	get_viewport().use_hdr_2d = false
	var we = get_tree().get_first_node_in_group("entorno")
	var partic = get_tree().get_nodes_in_group("particulas")
	if partic:
		partic.queue_free()
	if we:
		we.queue_free()
func volver():
	get_tree().change_scene_to_file("res://menu_principal.tscn")
