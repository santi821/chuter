extends CharacterBody2D




@export var bala_escena: PackedScene     # acá va bala_enemiga.tscn
@export var vida = 30
@export var distancia_vision = 300.0     # hasta dónde te detecta
@export var cadencia = 1.5               # segundos entre disparos

var jugador = null
var tiempo_disparo = 0.0                 # cuánto falta para disparar

func _ready():
	jugador = get_tree().get_first_node_in_group("jugador")
	tiempo_disparo = cadencia

func _physics_process(delta):
	if jugador == null:
		return
	tiempo_disparo -= delta
	var distancia = global_position.distance_to(jugador.global_position)
	if distancia < distancia_vision and tiempo_disparo <= 0:
		disparar()

# Crea la bala apuntando a la posición actual del jugador
func disparar():
	tiempo_disparo = cadencia
	var bala = bala_escena.instantiate()
	bala.global_position = global_position
	bala.direccion = global_position.direction_to(jugador.global_position)
	get_tree().current_scene.add_child(bala)

func recibir_dano(cantidad):
	vida -= cantidad
	if vida <= 0:
		queue_free()
