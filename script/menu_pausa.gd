extends Control



# Ruta de tu menú principal
const MENU_PRINCIPAL = "res://menu_principal.tscn"

# Cada variable guarda un botón, buscado por su nombre
@onready var boton_continuar = find_child("BotonContinuar", true, false)
@onready var boton_reiniciar = find_child("BotonReiniciar", true, false)
@onready var boton_menu = find_child("BotonMenu", true, false)
@onready var boton_salir = find_child("BotonSalir", true, false)
@onready var colorrecto = $"../ColorRect"
@onready var jugador = $"../.."
# Al empezar: oculta el menú y conecta cada botón con su función
func _ready():
	hide()
	boton_continuar.pressed.connect(continuar)
	boton_reiniciar.pressed.connect(reiniciar)
	boton_menu.pressed.connect(ir_al_menu)
	boton_salir.pressed.connect(salir)

# Detecta Escape ("ui_cancel" ya viene en Godot)
func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		if visible:
			continuar()
		elif not get_tree().paused: # si ya está pausado es porque moriste
			pausar()

# Muestra el panel y congela el mundo
func pausar():
	show()
	get_tree().paused = true

# Oculta el panel y sigue el juego
func continuar():
	hide()
	get_tree().paused = false

# Carga el nivel desde cero
func reiniciar():
	get_tree().paused = false
	Datos.reiniciar()
	get_tree().change_scene_to_file("res://esenas/niveles/lobby.tscn")

func ir_al_menu():
	get_tree().paused = false
	Datos.reiniciar()
	get_tree().change_scene_to_file("res://esenas/main_menu.tscn")

# Cierra el juego
func salir():
	get_tree().quit()
func vidabaja():
	colorrecto.visible = true
func vidaalta():
	colorrecto.visible = false
