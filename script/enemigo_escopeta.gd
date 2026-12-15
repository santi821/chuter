extends CharacterBody2D

@export var balas_por_disparo = 3     # cuántas balas tira cada vez
@export var apertura = 70         # ancho del abanico en grados
@export var bala_escena: PackedScene
@export var vida = 30
@export var velocidad = 60.0              # qué tan rápido camina
@export var distancia_frenado = 100.0     # a cuántos px de vos se queda
@export var distancia_vision = 300.0      # hasta dónde te detecta
@export var cadencia = 1.5                # segundos entre disparos

var jugador = null
var tiempo_disparo = 0.0

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING   # para juegos vistos desde arriba
	jugador = get_tree().get_first_node_in_group("jugador")
	tiempo_disparo = cadencia
	vida *= Datos.calcular_multiplicador()

func _physics_process(delta):
	if jugador == null:
		return
	tiempo_disparo -= delta
	var distancia = global_position.distance_to(jugador.global_position)

	# Camina solo si te ve y todavía está lejos
	if distancia < distancia_vision and distancia > distancia_frenado:
		velocity = global_position.direction_to(jugador.global_position) * velocidad
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	if distancia < distancia_vision and tiempo_disparo <= 0:
		disparar()

func disparar():
	tiempo_disparo = cadencia
	var direccion_base = global_position.direction_to(jugador.global_position)

	for i in range(balas_por_disparo):
		var bala = bala_escena.instantiate()
		bala.global_position = global_position
		var desvio = 0.0
		if balas_por_disparo > 1:
			desvio = deg_to_rad(randf_range(-apertura / 2, apertura / 2))   # dispersión al azar
		bala.direccion = direccion_base.rotated(desvio)
		bala.dano *= Datos.calcular_multiplicador()
		get_tree().current_scene.add_child(bala)

func recibir_dano(cantidad):
	if vida <= 0:
		return                   # ya estaba muerto, no suma dos veces
	vida -= cantidad
	if vida <= 0:
		jugador.sumar_moneda()
		queue_free()
