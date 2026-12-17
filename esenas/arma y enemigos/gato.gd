extends CharacterBody2D

@export var moneda_escena: PackedScene   # acá va moneda.tscn
@export var monedas_que_da = 7          # cuánto vale la moneda que suelta
@onready var nigacast:= $RayCast2D
@onready var linea := $Line2D
@export var vida = 40
@onready var disparando = false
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
		tiempo.start()
		disparando = true
func lineareset():
	linea.points[1] = Vector2.ZERO
func _on_timer_timeout():
	lineareset()
	tiempo_disparo = cadencia
func hacerlinea_rigga():
	linea.set_point_position(1, linea.to_local(nigacast.get_collision_point())) 
