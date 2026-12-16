extends Node2D

@export var enemigos: Array[PackedScene]   # cargá acá los 2 enemigos
@export var cantidad_oleadas = 5
@export var enemigos_por_oleada = 10       # en total: 5 de cada tipo
@export var espera_entre_enemigos = 0.5
@export var espera_entre_oleadas = 40.0

var vivos = []   # enemigos de la oleada actual

func _ready() -> void:
	enemigos_por_oleada += Datos.niveles_superados   # +1 enemigo por cada nivel superado
	iniciar_oleadas()

func iniciar_oleadas():
	await esperar(2.0)

	for oleada in range(cantidad_oleadas):
		avisar("Oleada " + str(oleada + 1) + " / " + str(cantidad_oleadas))

		for i in range(enemigos_por_oleada):
			generar(i)
			await esperar(espera_entre_enemigos)

		await esperar_que_mueran()

		if oleada < cantidad_oleadas - 1:
			avisar("Oleada superada, preparate...")
			await esperar(espera_entre_oleadas)

	avisar("¡Nivel completado!")
	await esperar(3.0)
	get_tree().change_scene_to_file("res://esenas/niveles/tienda.tscn")

# Va alternando: uno de cada tipo, cada cual en su punto
func generar(numero):
	var copia = enemigos[numero % enemigos.size()].instantiate()
	var punto = get_child(numero % get_child_count())
	get_tree().current_scene.add_child(copia)
	copia.global_position = punto.global_position
	vivos.append(copia)

func esperar_que_mueran():
	while not vivos.is_empty():
		await esperar(0.5)
		vivos = vivos.filter(func(e): return is_instance_valid(e))

func avisar(texto):
	get_tree().call_group("jugador", "mostrar_oleada", texto)

func esperar(segundos):
	await get_tree().create_timer(segundos, false).timeout
