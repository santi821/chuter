extends CharacterBody2D

@export var moneda_escena: PackedScene   # acá va moneda.tscn
@export var monedas_que_da = 5           # cuántas monedas suelta
@export var bala_escena: PackedScene
@export var vida_minima = 20             # lo mínimo que puede tener al nacer
@export var vida_maxima = 40             # lo máximo que puede tener al nacer
@export var velocidad = 60.0             # qué tan rápido camina
@export var distancia_frenado = 100.0    # a cuántos px de vos se queda
@export var distancia_vision = 300.0     # hasta dónde te detecta
@export var cadencia = 1.5               # segundos entre disparos
@onready var sprai = $Sprite2D
@export var isHitler: bool
const vidamediahitler = preload("res://asset/vida_neutra_hitler.png")
const vidabajahitler = preload("res://asset/vida_baja.png")
var vida = 30                            # la vida real; la sortea sortear_vida()
var vida_inicial = 30                    # con cuánta vida nació (para calcular porcentajes)
var jugador = null
@onready var contenevistan = null
var tiempo_disparo = 0.0
@onready var tempo = null
@onready var sangre = $SangreParti

func _ready():
	tempo = get_tree().get_first_node_in_group("tempo")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING   # para juegos vistos desde arriba
	jugador = get_tree().get_first_node_in_group("jugador")
	tiempo_disparo = cadencia
	contenevistan = get_tree().get_first_node_in_group("contenevistan")
	sortear_vida()
	tempo.timeout.connect(_on_timer_timeout)
	if not isHitler:
		monedas_que_da = 15

# Elige una vida al azar entre vida_minima y vida_maxima
func sortear_vida():
	var minimo = min(vida_minima, vida_maxima)   # por si pusiste los valores al revés
	var maximo = max(vida_minima, vida_maxima)
	vida = randi_range(minimo, maximo)
	vida *= Datos.calcular_multiplicador()
	vida_inicial = vida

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
	if jugador.tiemposlow == true and not isHitler:
		velocidad = 300
		cadencia = 0.1
	elif jugador.tiemposlow == false and not isHitler:
		velocidad = 100
		cadencia = 0.3

func disparar():
	tiempo_disparo = cadencia
	var bala = bala_escena.instantiate()
	bala.global_position = global_position
	bala.direccion = global_position.direction_to(jugador.global_position)
	bala.dano *= Datos.calcular_multiplicador()
	get_tree().current_scene.add_child(bala)

func recibir_dano(cantidad):
	sangre.restart()
	var twin2 = create_tween()
	modulate = Color.DARK_RED
	twin2.tween_property(self, "modulate", Color.WHITE, 0.1)
	# Los sprites cambian según el porcentaje de vida, porque ahora la vida es al azar
	if vida <= vida_inicial * 0.66 and vida > vida_inicial * 0.33 and isHitler:
		sprai.texture = vidamediahitler
	elif vida <= vida_inicial * 0.33 and isHitler:
		sprai.texture = vidabajahitler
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

func create_afterimage():
	if isHitler:
		return
	var rastro = Sprite2D.new()
	rastro.texture = sprai.texture
	contenevistan.add_child(rastro)
	rastro.global_position = sprai.global_position
	rastro.global_rotation = sprai.global_rotation
	rastro.global_scale = sprai.global_scale
	rastro.z_index = -1
	var twin = create_tween()
	twin.set_parallel(true)
	twin.tween_property(rastro, "modulate:a", 0.0, 0.5)
	twin.tween_property(rastro, "modulate:r", 0.1, 0.5)
	twin.tween_property(rastro, "modulate:g", 1.2, 0.3)
	twin.tween_property(rastro, "modulate:b", 1.5, 1.1)
	twin.chain().tween_callback(rastro.queue_free)

func _on_timer_timeout():
	create_afterimage()
