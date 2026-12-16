extends CharacterBody2D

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
@onready var sangre = $SangreParti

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
	sangre.restart()
	var twin2 = create_tween()
	modulate = Color.DARK_RED
	twin2.tween_property(self, "modulate", Color.WHITE, 0.1)
	AudioPlayeroDeEnemigo.stream = aw
	AudioPlayeroDeEnemigo.play()
	if vida <= 0:
		return                   # ya estaba muerto, no suma dos veces
	vida -= cantidad
	if vida <= 0:
		jugador.sumar_moneda()
		queue_free()
