extends Area2D

@export var dano = 10
@export var fuerza = 1500.0
@export var frenado = 3000.0
@export var escala_lenta = 0.5
@export var duracion_lenta = 1.0   # segundos reales

@onready var particulas = $CPUParticles2D
@onready var timer = $Timer
var empujados = []
var lenta_activa = false

# compartidas entre todas las explosiones
static var explosiones_lentas = 0
static var escala_previa = 1.0
static var camara_previa = false
@onready var jugador = null

func _ready() -> void:
	var jugador = get_tree().get_first_node_in_group("jugador")
	timer.start()
	timer.timeout.connect(_on_timer_timeout)
	activar_camara_lenta()
	particulas.one_shot = true
	particulas.restart()

	var tween = create_tween()
	tween.tween_property(self, "self_modulate:a", 0.0, 0.3)

	await get_tree().physics_frame
	await get_tree().physics_frame

	for cuerpo in get_overlapping_bodies():
		if cuerpo.is_in_group("jugador") or cuerpo.is_in_group("enemigo"):
			var direccion = global_position.direction_to(cuerpo.global_position)
			if direccion == Vector2.ZERO:
				direccion = Vector2.UP
			empujados.append({"cuerpo": cuerpo, "velocidad": direccion * fuerza})
			if cuerpo.has_method("recibir_dano"):
				cuerpo.recibir_dano(dano)

	await particulas.finished
	while not empujados.is_empty() or lenta_activa:
		await get_tree().process_frame

func _physics_process(delta):
	for dato in empujados.duplicate():
		if not is_instance_valid(dato.cuerpo):
			empujados.erase(dato)
			continue
		var choque = dato.cuerpo.move_and_collide(dato.velocidad * delta)
		if choque:
			var normal = choque.get_normal()
			dato.cuerpo.move_and_collide(choque.get_remainder().slide(normal))
			dato.velocidad = dato.velocidad.slide(normal)
		dato.velocidad = dato.velocidad.move_toward(Vector2.ZERO, frenado * delta)
		if dato.velocidad.is_zero_approx():
			empujados.erase(dato)

func activar_camara_lenta():
	var jugador = get_tree().get_first_node_in_group("jugador")
	if jugador.camaralenta == true:
		return
	jugador.camaralenta = true
	jugador.viñetaenable()
	if explosiones_lentas == 0:
		escala_previa = Engine.time_scale
		if jugador:
			camara_previa = jugador.camaralenta
	explosiones_lentas += 1
	lenta_activa = true
	Engine.time_scale = 0.5
	get_tree().create_timer(duracion_lenta, true, false, true).timeout.connect(quitar_camara_lenta)

func quitar_camara_lenta():
	var jugador = get_tree().get_first_node_in_group("jugador")
	if not lenta_activa:
		return
	jugador.viñetadisable()
	lenta_activa = false
	explosiones_lentas -= 1
	if explosiones_lentas > 0:
		return
	Engine.time_scale = escala_previa
	if jugador:
		jugador.camaralenta = false

func _exit_tree():
	quitar_camara_lenta()   # por si cambia la escena en plena explosión
func _on_timer_timeout():
	queue_free()
func _draw():
	var colision = $CollisionShape2D
	draw_circle(colision.position, colision.shape.radius, Color(18.892, 9.912, 0.0, 0.4))
