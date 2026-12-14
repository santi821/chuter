extends Marker2D




@export var escena: PackedScene
@export var cantidad_oleadas = 5           # cuántas oleadas hay
@export var enemigos_por_oleada = 15       # enemigos en cada oleada
@export var espera_entre_enemigos = 5.5    # segundos entre uno y otro
@export var espera_entre_oleadas = 40.0    # descanso entre oleadas

func _ready() -> void:
	iniciar_oleadas()

# Recorre todas las oleadas, una atrás de otra
func iniciar_oleadas():
	await esperar(2.0)   # respiro antes de empezar

	for oleada in range(cantidad_oleadas):
		print("Oleada ", oleada + 1)

		for i in range(enemigos_por_oleada):
			generar()
			await esperar(espera_entre_enemigos)

		# Después de la última no hace falta descansar
		if oleada < cantidad_oleadas - 1:
			await esperar(espera_entre_oleadas)

	print("Terminaron las oleadas")

# Crea un enemigo donde está el Marker2D
func generar():
	var copia = escena.instantiate()
	get_tree().current_scene.add_child(copia)
	copia.global_position = global_position

# Frena la función la cantidad de segundos que le pases
func esperar(segundos):
	await get_tree().create_timer(segundos, false).timeout
