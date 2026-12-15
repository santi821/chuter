extends CharacterBody2D

@export var bala_escena: PackedScene
@export var vida = 30
@export var velocidad = 60.0              # qué tan rápido camina
@export var distancia_frenado = 100.0     # a cuántos px de vos se queda
@export var distancia_vision = 300.0      # hasta dónde te detecta
@export var cadencia = 1.5                # segundos entre disparos
@onready var sprai = $Sprite2D
const vidamediahitler = preload("res://asset/vida_neutra_hitler.png")
const vidabajahitler = preload("res://asset/vida_baja.png")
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
	var bala = bala_escena.instantiate()
	bala.global_position = global_position
	bala.direccion = global_position.direction_to(jugador.global_position)
	bala.dano *= Datos.calcular_multiplicador()
	get_tree().current_scene.add_child(bala)

func recibir_dano(cantidad):
	var twin2 = create_tween()
	modulate = Color.DARK_RED
	twin2.tween_property(self, "modulate", Color.WHITE, 0.05)
	if vida <= 20 and vida > 10:
		sprai.texture = vidamediahitler
	elif vida <= 10:
		sprai.texture = vidabajahitler
	if vida <= 0:
		return                   # ya estaba muerto, no suma dos veces
	vida -= cantidad
	if vida <= 0:
		jugador.sumar_moneda()
		queue_free()
