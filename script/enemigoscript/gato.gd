extends CharacterBody2D
@export var explosion_escena: PackedScene
@export var moneda_escena: PackedScene   # acá va moneda.tscn
@export var monedas_que_da = 7           # cuántas monedas suelta
@onready var nigacast: RayCast2D = $RayCast2D
@onready var linea := $Line2D
@export var vida_minima = 50             # lo mínimo que puede tener al nacer
@export var vida_maxima = 70             # lo máximo que puede tener al nacer
var vida = 60                            # la vida real; la sortea sortear_vida()
@onready var damage_buffer = 0.0
@export var datos: EnemigoData
var tiempo_fantasma = 0.0
const dps := 8
@onready var disparando = false
var punto_mira = Vector2.ZERO
@export var suavidad_mira = 3.0   # más bajo = más retraso
@export var velocidad = 60.0              # qué tan rápido camina
@export var distancia_frenado = 100.0     # a cuántos px de vos se queda
@export var distancia_vision = 300.0      # hasta dónde te detecta
@export var cadencia = 1.5                # segundos entre disparos
@onready var sprai = $AnimatedSprite2D
@onready var recargando = false
var jugador = null
var tiempo_disparo = 0.0
@onready var tiempo = $Tiempo
@onready var laserparti = $laserparti
var colision_jugador = null
@onready var sangre = $SangreParti
@export var intervalo_chispa = 0.08   # cada cuántos segundos sale una ráfaga nueva
var tiempo_chispa = 0.0
@export var largo_laser = 2000.0   # alcance real del rayo, independiente de la visión
@export var tiempo_carga = 0.4     # segundos que tarda el láser en llegar a su largo completo
var progreso_laser = 0.0   #0 = nada, 1 = si.

func _ready():
	if datos:
		vida = datos.vida
		velocidad = datos.velocidad
		monedas_que_da = datos.monedas_que_da
		if datos.sprite_frames:
			sprai.sprite_frames = datos.sprite_frames
		if datos.material:
			sprai.material = datos.material
	laserparti.top_level = true
	sprai.play("idle")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING   # para juegos vistos desde arriba
	jugador = get_tree().get_first_node_in_group("jugador")
	colision_jugador = jugador.get_node("CollisionShape2D")
	punto_mira = colision_jugador.global_position
	tiempo_disparo = cadencia
	tiempo.timeout.connect(_on_timer_timeout)
	sortear_vida()

# Elige una vida al azar entre vida_minima y vida_maxima
func sortear_vida():
	var minimo = min(vida_minima, vida_maxima)   # por si pusiste los valores al revés
	var maximo = max(vida_minima, vida_maxima)
	vida = randi_range(minimo, maximo)
	vida *= Datos.calcular_multiplicador()

func _physics_process(delta):
	if jugador == null:
		print("No hay jugador, nigga - gato")
		return
	punto_mira = punto_mira.lerp(colision_jugador.global_position, suavidad_mira * delta)
	var dir = global_position.direction_to(punto_mira)
	nigacast.target_position = nigacast.to_local(global_position + dir * 600)
	nigacast.force_raycast_update()
	tiempo_disparo -= delta
	var distancia = global_position.distance_to(jugador.global_position)
	if sprai.animation == "atack" and (sprai.frame == 18 or not sprai.is_playing()):
		sprai.play("idle")
	# Camina solo si te ve y todavía está lejos
	if distancia < distancia_vision and distancia > distancia_frenado and not disparando:
		velocity = global_position.direction_to(jugador.global_position) * velocidad
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if distancia < distancia_vision and tiempo_disparo <= 0 and not recargando and not disparando and nigacast.is_colliding():
		sprai.play("atack")
		carlos()
	if sprai.animation == "atack" and sprai.frame >= 4 and sprai.frame <= 13:
		progreso_laser = min(progreso_laser + delta / tiempo_carga, 1.0)
		hacerlinea_rigga()
	else:
		lineareset()
		disparando = false
	if nigacast.is_colliding() and sprai.animation == "atack" and sprai.frame >= 4 and sprai.frame <= 13 and progreso_laser >= 1.0:
		var collider := nigacast.get_collider()
		if collider.is_in_group("jugador"):
			damage_buffer += dps * delta
			if damage_buffer >= 1.0:
				var whole_damage := int(damage_buffer)
				collider.recibir_dano(whole_damage)
				damage_buffer -= whole_damage
	else:
		damage_buffer = 0.0 # Resets leftover fractional damage when the ray misses
	if datos == null or not datos.fantasmas:
		return
	tiempo_fantasma -= delta
	if tiempo_fantasma <= 0:
		tiempo_fantasma = randf_range(0.3, 1.2)   # cada cuánto sale uno, al azar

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
		explosionar()
		soltar_moneda()
		queue_free()

func explosionar():
	var explosion = explosion_escena.instantiate()
	explosion.position = global_position
	get_tree().current_scene.add_child.call_deferred(explosion)

func soltar_moneda():
	for i in monedas_que_da:
		var moneda = moneda_escena.instantiate()
		moneda.valor = 1
		moneda.global_position = global_position + Vector2.from_angle(randf() * TAU) * randf_range(8.0, 24.0)
		# deferred: no se puede crear una Area2D en medio de un choque de físicas
		get_tree().current_scene.add_child.call_deferred(moneda)

func carlos():
	while sprai.is_playing() and sprai.frame != 4:
		await sprai.frame_changed
	disparando = true
	while sprai.frame <= 13 and sprai.is_playing():
		await sprai.frame_changed
	if recargando == false:
		recargando = true
		tiempo.start()

func lineareset():
	linea.set_point_position(1, Vector2.ZERO)
	laserparti.emitting = false
	progreso_laser = 0.0

func _on_timer_timeout():
	recargando = false #este es el cooldown despues de disparar maldito rojo

func hacerlinea_rigga():
	var punto_final: Vector2
	if nigacast.is_colliding():
		punto_final = nigacast.get_collision_point()   # chocó con jugador o pared
	else:
		punto_final = punto_mira                       # no chocó: cae al piso donde apuntaba
	var local = linea.to_local(punto_final) * progreso_laser   # el láser crece desde el gato
	linea.set_point_position(1, local)
	tiempo_chispa -= get_physics_process_delta_time()
	if tiempo_chispa <= 0:
		tiempo_chispa = intervalo_chispa
		if nigacast.is_colliding():
			crear_chispas(punto_final, nigacast.get_collision_normal())
		else:
			crear_chispas(punto_final)   # piso

func crear_chispas(pos: Vector2, normal := Vector2.ZERO):
	var s = laserparti.duplicate()
	s.one_shot = true
	s.top_level = true
	s.emitting = false
	get_tree().current_scene.add_child(s)
	s.global_position = pos
	if normal != Vector2.ZERO:
		s.rotation = normal.angle()   # las chispas salen rebotando de la pared
	s.emitting = true
	s.finished.connect(s.queue_free)
func crear_fantasma():
	var f = Sprite2D.new()
	f.texture = sprai.sprite_frames.get_frame_texture(sprai.animation, sprai.frame)
	f.flip_h = sprai.flip_h
	f.centered = sprai.centered
	f.offset = sprai.offset
	f.modulate = Color(1, 0.1, 0.1, 0.7)           # rojo
	f.material = sprai.material                     # el mismo glitch, para que se vea roto
	get_tree().current_scene.add_child(f)
	f.global_position = sprai.global_position + Vector2(randf_range(-14, 14), randf_range(-10, 10))
	f.global_scale = sprai.global_scale

	var twin = f.create_tween()                     # ojo: f.create_tween, no create_tween
	twin.tween_property(f, "modulate:a", 0.0, randf_range(0.15, 0.4))
	twin.tween_callback(f.queue_free)
