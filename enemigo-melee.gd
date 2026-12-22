extends CharacterBody2D

@export var moneda_escena: PackedScene   # acá va moneda.tscn
@export var monedas_que_da = 3           # cuántas monedas suelta
@export var vida_minima = 20             # lo mínimo que puede tener al nacer
@export var vida_maxima = 40             # lo máximo que puede tener al nacer
@export var daño = 10                    # daño de cada golpe
@export var velocidad = 80.0             # qué tan rápido persigue
@export var distancia_vision = 300.0     # campo de visión: si estás dentro, te persigue
@export var distancia_ataque = 30.0      # a qué distancia te pega
@export var cooldown_ataque = 1.0        # segundos entre un golpe y otro

var vida = 30                            # la vida real; la sortea sortear_vida()
var jugador = null
var tiempo_ataque = 0.0                  # cuánto falta para poder pegar de nuevo

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING   # para juegos vistos desde arriba
	jugador = get_tree().get_first_node_in_group("jugador")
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
	tiempo_ataque -= delta
	var distancia = global_position.distance_to(jugador.global_position)

	# Si estás dentro del campo de visión, va hacia vos sin parar
	if distancia < distancia_vision:
		velocity = global_position.direction_to(jugador.global_position) * velocidad
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	# Si está lo bastante cerca y ya pasó el cooldown, te pega
	if distancia < distancia_ataque and tiempo_ataque <= 0:
		jugador.recibir_dano(daño * Datos.calcular_multiplicador())
		tiempo_ataque = cooldown_ataque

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
