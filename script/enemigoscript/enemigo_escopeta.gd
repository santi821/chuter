extends CharacterBody2D

@export var moneda_escena: PackedScene   # acá va moneda.tscn
@export var monedas_que_da = 3           # cuántas monedas suelta
@export var balas_por_disparo = 3        # cuántas balas tira cada vez
@export var apertura = 70.0              # ancho del abanico en grados
@export var bala_escena: PackedScene
@export var vida_minima = 20             # lo mínimo que puede tener al nacer
@export var vida_maxima = 40             # lo máximo que puede tener al nacer
@export var daño = 10
@export var velocidad = 60.0             # qué tan rápido camina
@export var distancia_frenado = 100.0    # a cuántos px de vos se queda
@export var distancia_vision = 300.0     # hasta dónde te detecta
@export var cadencia = 1.5               # segundos entre disparos

var vida = 30                            # la vida real; la sortea sortear_vida()
var jugador = null
var tiempo_disparo = 0.0

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING   # para juegos vistos desde arriba
	jugador = get_tree().get_first_node_in_group("jugador")
	tiempo_disparo = cadencia
	sortear_vida()

# Elige una vida al azar entre vida_minima y vida_maxima
func sortear_vida():
	var minimo = min(vida_minima, vida_maxima)   # por si pusiste los valores al revés
	var maximo = max(vida_minima, vida_maxima)
	vida = randi_range(minimo, maximo)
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
		bala.dano = daño * Datos.calcular_multiplicador()
		get_tree().current_scene.add_child(bala)

func recibir_dano(cantidad):
	if vida <= 0:
		return
	vida -= cantidad
	if vida <= 0:
		soltar_moneda()
		queue_free()

func soltar_moneda():
	for i in monedas_que_da:
		var moneda = moneda_escena.instantiate()
		moneda.valor = 1
		moneda.global_position = global_position + Vector2.from_angle(randf() * TAU) * randf_range(8.0, 24.0)
		# deferred: no se puede crear una Area2D en medio de un choque de físicas
		get_tree().current_scene.add_child.call_deferred(moneda)
