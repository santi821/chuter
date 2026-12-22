extends CharacterBody2D
@export var moneda_escena: PackedScene   # acá va moneda.tscn
@export var monedas_que_da = 1           # cuánto vale la moneda que suelta
@export var vida = 30
@export var velocidad = 80.0
@export var distancia_vision = 250.0
@export var dano_ataque = 10
@export var distancia_ataque = 30.0
@export var cooldown_ataque = 1.0
@onready var AudioPlayeroDeEnemigo = $AudioStreamPlayer2D
const aw = preload("res://audio/nigatres.mp3")
var jugador = null
var tiempo_ataque = 0.0

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	jugador = get_tree().get_first_node_in_group("jugador")
	vida *= Datos.calcular_multiplicador()
	dano_ataque *= Datos.calcular_multiplicador()
	

func _physics_process(delta):
	if jugador == null:
		return

	tiempo_ataque -= delta
	var distancia = global_position.distance_to(jugador.global_position)

	if distancia < distancia_vision:
		var direccion = global_position.direction_to(jugador.global_position)
		velocity = direccion * velocidad
	else:
		velocity = Vector2.ZERO

	if distancia < distancia_ataque and tiempo_ataque <= 0:
		jugador.recibir_dano(dano_ataque)
		tiempo_ataque = cooldown_ataque

	move_and_slide()

func recibir_dano(cantidad):
	AudioPlayeroDeEnemigo.stream = aw
	AudioPlayeroDeEnemigo.play()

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
