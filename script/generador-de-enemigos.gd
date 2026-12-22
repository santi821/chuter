extends Marker2D

@export var escena: PackedScene
@export var cantidad_oleadas = 5           # cuántas oleadas hay
@export var enemigos_por_oleada = 5       # enemigos en cada oleada
@export var espera_entre_enemigos = 3    # segundos entre uno y otro
@export var espera_entre_oleadas = 3    # descanso después de matar a todos
@export var puntos: Array[Marker2D] = []
var vivos = []   # enemigos de la oleada actual

func _ready() -> void:
	iniciar_oleadas()

func iniciar_oleadas():
	await esperar(2.0)

	for oleada in range(cantidad_oleadas):
		avisar("Oleada " + str(oleada + 1) + " / " + str(cantidad_oleadas))

		for i in range(enemigos_por_oleada):
			generar()
			await esperar(espera_entre_enemigos)

		await esperar_que_mueran()

		if oleada < cantidad_oleadas - 1:
			avisar("Oleada superada, preparate...")
			await esperar(espera_entre_oleadas)

		avisar("¡Nivel completado!")
	await esperar(3.0)
	get_tree().change_scene_to_file("res://esenas/niveles/tienda.tscn")
func generar():
	var copia = escena.instantiate()
	get_tree().current_scene.add_child(copia)
	var lugar: Marker2D = self
	if not puntos.is_empty():
		lugar = puntos.pick_random()
	copia.global_position = lugar.global_position
	vivos.append(copia)

# Revisa cada medio segundo si todavía queda alguno
func esperar_que_mueran():
	while not vivos.is_empty():
		await esperar(0.5)
		# Deja en la lista solo a los que siguen existiendo
		vivos = vivos.filter(func(e): return is_instance_valid(e))

func esperar(segundos):
	await get_tree().create_timer(segundos, false).timeout
func avisar(texto):
	get_tree().call_group("jugador", "mostrar_oleada", texto)
