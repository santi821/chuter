extends CharacterBody2D

@export var moneda_escena: PackedScene   # acá va moneda.tscn
@export var monedas_que_da = 7          # cuánto vale la moneda que suelta
@onready var nigacast:= $RayCast2D
@onready var linea := $Line2D
@export var vida = 40
@onready var disparando = false
var punto_mira = Vector2.ZERO
@export var suavidad_mira = 3.0   # más bajo = más retraso
@export var velocidad = 60.0              # qué tan rápido camina
@export var distancia_frenado = 100.0     # a cuántos px de vos se queda
@export var distancia_vision = 300.0      # hasta dónde te detecta
@export var cadencia = 1.5                # segundos entre disparos
@onready var sprai = $AnimatedSprite2D
var jugador = null
var tiempo_disparo = 0.0
@onready var tiempo = $Tiempo
@onready var sangre = $SangreParti
func _ready():
	sprai.play("idle")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING   # para juegos vistos desde arriba
	jugador = get_tree().get_first_node_in_group("jugador")
	punto_mira = jugador.global_position
	tiempo_disparo = cadencia
	vida *= Datos.calcular_multiplicador()
func _physics_process(delta):
	punto_mira = punto_mira.lerp(jugador.global_position, suavidad_mira * delta)
	punto_mira = jugador.global_position
	var dir = global_position.direction_to(punto_mira)
	nigacast.target_position = nigacast.to_local(global_position + dir * distancia_vision)
	nigacast.force_raycast_update()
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
	if distancia < distancia_vision and tiempo_disparo <= 0 and nigacast.is_colliding():
		sprai.play("atack")
		carlos()



func recibir_dano(cantidad):
	sangre.restart()
	var twin2 = create_tween()
	modulate = Color.DARK_RED
	twin2.tween_property(self, "modulate", Color.WHITE, 0.1)
	#if vida <= 20 and vida > 10:
		#sprai.texture =
	#elif vida <= 10:
		#sprai.texture = 
	if vida <= 0:
		return
	vida -= cantidad
	if vida <= 0:
		soltar_moneda()
		queue_free()
	

func soltar_moneda():
	var moneda = moneda_escena.instantiate()
	moneda.valor = monedas_que_da
	moneda.global_position = global_position
	# deferred: no se puede crear una Area2D en medio de un choque de físicas
	get_tree().current_scene.add_child.call_deferred(moneda)
func carlos():
	while sprai.is_playing() and sprai.frame != 4:
		await sprai.frame_changed
	if sprai.frame == 4:
		lineareset()
		hacerlinea_rigga()
		tiempo.start() #este es el tiempo en el que se dispara
		disparando = true
func lineareset():
	linea.set_point_position(1, Vector2.ZERO)
func _on_timer_timeout():
	lineareset()
	disparando = false
	tiempo_disparo = cadencia #este es el cooldown despues de disparar maldito rojo
func hacerlinea_rigga():
	if nigacast.is_colliding():
		# el rayo chocó con algo: la línea llega hasta el punto de choque
		linea.set_point_position(1, linea.to_local(nigacast.get_collision_point()))
	else:
		# no chocó con nada: la línea llega hasta el final del rayo (evita un punto inválido)
		linea.set_point_position(1, linea.to_local(nigacast.to_global(nigacast.target_position)))
