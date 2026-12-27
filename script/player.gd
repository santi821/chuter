extends CharacterBody2D


@export var speed = 150.0
@export var vida_maxima = 100
@export var velocidad_dash = 600.0
@export var duracion_dash = 0.15
@export var espera_dash = 0.8
@export var tiemposlow = false
var camaralenta = false
@export var espera_slow = 10.0      # descanso del sandevistan

var armas = []          # lista de armas del jugador
var arma_actual = 0     # cuál se está usando
var ultima_direccion = "abajo"
var vida = 100
var direccion_dash = Vector2.ZERO
var tiempo_dash = 0.0
var tiempo_espera = 0.0
var velocidad_base = 150.0          # velocidad sin sandevistan
var tiempo_slow = 0.0               # cuánto le queda al sandevistan
var tiempo_espera_slow = 0.0        # cuánto falta para usarlo otra vez

@onready var label_oleada = $CanvasLayer/LabelOleada
@onready var label_monedas = $CanvasLayer/LabelMonedas
@onready var sprite = $AnimatedSprite2D
@onready var label = $CanvasLayer/Label
@onready var barradevida = $CanvasLayer/ProgressBar
@onready var menu_muerte = $CanvasLayer/MenuMuerte
@onready var boton_reintentar = $CanvasLayer/MenuMuerte/VBoxContainer/BotonReintentar
@onready var boton_salir = $CanvasLayer/MenuMuerte/VBoxContainer/BotonSalir
@onready var Tempo = $Timer
@onready var efectosandevistanimagen = $"../Contenevistan"
const ugh = preload("res://audio/nigaga.mp3")
@onready var audioplayer = $AudioStreamPlayer2D
@onready var escopeta = $escopeta
@onready var carlos = false
@onready var viñeta = $"CanvasLayer/viñeta"
@onready var menupausa = $CanvasLayer/MenuPausa
@onready var sangre = $SangreParti
@onready var cam = $Camera2D
@onready var azul = $CanvasLayer/azul
@onready var dashtime = $dash
var audio_lento = false
var twin_parpadeorigga : Tween

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	dashtime.timeout.connect(ondashtimeout)
	# Aplica las mejoras compradas
	vida_maxima = Datos.calcular_vida_maxima()
	espera_dash = Datos.calcular_espera_dash()
	azul.visible = false
	velocidad_base = speed
	add_to_group("bala_enemiga")   # para que el parry la reconozca

	vida = vida_maxima
	actualizar_label()
	menu_muerte.hide()
	Tempo.timeout.connect(_on_timer_timeout)
	boton_reintentar.pressed.connect(reintentar)
	boton_salir.pressed.connect(salir)
	armas = [escopeta, $ArmaMelee, $metralleta]
	activar_arma(0)
# Al salir del nivel, el tiempo vuelve a la normalidad
func _exit_tree():
	Engine.time_scale = 1.0

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		empezar_dash()
	if event.is_action_pressed("cambiar_arma"):
		arma_actual = (arma_actual + 1) % armas.size()
		activar_arma(arma_actual)
	
func empezar_dash():
	if tiempo_espera > 0:
		return
	direccion_dash = global_position.direction_to(get_global_mouse_position())
	tiempo_dash = duracion_dash
	tiempo_espera = espera_dash

func _physics_process(delta):
	if carlos == true:
		return
	tiempo_espera -= delta
	controlar_sandevistan(delta / Engine.time_scale)   # segundos reales
	var direction = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	
	if tiempo_dash > 0:
		tiempo_dash -= delta
		direction = direccion_dash
		velocity = direccion_dash * velocidad_dash
		dash_cam()
	else:
		velocity = direction * speed
	
	move_and_slide()
	animar(direction)
	if camaralenta != audio_lento:  # CAMBIADO: solo cuando cambia
		audio_lento = camaralenta
		if camaralenta:
			$AudioControl.activar()
		else:
			$AudioControl.desactivar()
				

func controlar_sandevistan(delta_real):
	if tiemposlow:
		tiempo_slow -= delta_real
		# Se apaga solo o si volvés a apretar el botón
		if tiempo_slow <= 0 or Input.is_action_just_pressed("sandevistan"):
			desactivar_sandevistan()
	else:
		tiempo_espera_slow -= delta_real
		if tiempo_espera_slow <= 0 and Input.is_action_just_pressed("sandevistan") and not camaralenta:
			activar_sandevistan()

func activar_sandevistan():
	#$AudioControl.activar()
	var taiwan = create_tween()
	azul.visible = true
	taiwan.tween_property(cam, "zoom", Vector2(3.9, 3.9), 0.05)
	taiwan.tween_property(cam, "zoom", Vector2(4.2, 4.2), 0.1)
	tiemposlow = true
	camaralenta = true
	tiempo_slow = Datos.calcular_duracion_slow()
	Engine.time_scale = 0.2
	speed = velocidad_base * 3
	sprite.speed_scale = 3.0
	duracion_dash / 3
	Tempo.start()

func desactivar_sandevistan():
	#$AudioControl.desactivar()
	var taiwan = create_tween()
	taiwan.tween_property(cam, "zoom", Vector2(3.9, 3.9), 0.05)
	taiwan.tween_property(cam, "zoom", Vector2(4, 4), 0.3)
	azul.visible = false
	tiemposlow = false
	camaralenta = false
	tiempo_espera_slow = espera_slow
	Engine.time_scale = 1.0
	speed = velocidad_base
	sprite.speed_scale = 1.0
	Tempo.stop()
	duracion_dash * 3

func animar(direction):
	if direction == Vector2.ZERO:
		sprite.play("quieto para " + ultima_direccion)
	elif abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			ultima_direccion = "derecha"
			sprite.play("correr para derecha")
		else:
			ultima_direccion = "izquierda"
			sprite.play("correr para izquierda")
	else:
		if direction.y > 0:
			ultima_direccion = "abajo"
			sprite.play("correr para abajo")
		else:
			ultima_direccion = "arriba"
			sprite.play("correr para arriba")

func recibir_dano(cantidad):
	if not sangre.emitting:
		sangre.restart()
	else:
		sangre.duplicate()
	sangre.restart()
	if twin_parpadeorigga:
		twin_parpadeorigga.kill()          # mata el tween anterior para que no pelee con el nuevo
	modulate = Color.DARK_RED     # reinicia el color desde cero en cada herida
	twin_parpadeorigga = create_tween()
	twin_parpadeorigga.tween_property(self, "modulate", Color.WHITE, 0.1)
	if vida <= 0:
		return
	vida -= cantidad
	actualizar_label()
	if vida <= 0:
		morir()
		menupausa.vidaalta()
	if vida <= 35 and vida > 0:
		menupausa.vidabaja()

func actualizar_label():
	barradevida.max_value = vida_maxima
	barradevida.value = int(max(vida, 0))
	if vida > 35:
		menupausa.vidaalta()

func morir():
	desactivar_sandevistan()
	label.hide()
	label_monedas.hide()
	label_oleada.hide()
	menu_muerte.show()
	get_tree().paused = true

func reintentar():
	get_tree().paused = false
	Datos.reiniciar()
	get_tree().change_scene_to_file("res://esenas/niveles/lobby.tscn")   # vuelve al primer nivel

func salir():
	get_tree().quit()

func create_afterimage():
	var rastro = Sprite2D.new()
	rastro.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	efectosandevistanimagen.add_child(rastro)
	rastro.global_position = sprite.global_position
	rastro.global_rotation = sprite.global_rotation
	rastro.global_scale = sprite.global_scale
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
	if escopeta.visible:
		escopeta.create_afterimage()

func sumar_moneda(cantidad = 1):
	Datos.monedas += cantidad


func mostrar_oleada(texto):
	label_oleada.text = texto
func dash_cam():
	if not tiemposlow:
		var taiwan = create_tween()
		taiwan.tween_property(cam, "zoom", Vector2(3.6, 3.6), 0.05)
		taiwan.tween_property(cam, "zoom", Vector2(4.0, 4.0), 0.05)
		dashtime.start()
func dash_image():
	var rastro = Sprite2D.new()
	rastro.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	efectosandevistanimagen.add_child(rastro)
	rastro.global_position = sprite.global_position
	rastro.global_rotation = sprite.global_rotation
	rastro.global_scale = sprite.global_scale
	rastro.z_index = -1
	var twin = create_tween()
	twin.set_parallel(true)
	twin.tween_property(rastro, "modulate:a", 0.0, 0.5)
	twin.chain().tween_callback(rastro.queue_free)
	dashtime.stop()
func ondashtimeout():
	dash_image()
# Elimina las balas enemigas que estén dentro de la zona
# Elimina las balas enemigas que estén dentro de la zona
# Muestra y activa el arma elegida; apaga las demás
func activar_arma(indice):
	for i in range(armas.size()):
		var activa = (i == indice)
		armas[i].visible = activa
		armas[i].set_process(activa)
		armas[i].set_physics_process(activa)
func activarelcodigorigga():
	carlos = true
func desactivarelcodigorigga():
	carlos = false
func viñetaenable():
	var twin = create_tween()
	twin.set_ignore_time_scale(true)
	twin.tween_property(viñeta, "material:shader_parameter/alpha", 0.3, 0.3)
func viñetadisable():
	var twin = create_tween()
	twin.set_ignore_time_scale(true)
	twin.tween_property(viñeta, "material:shader_parameter/alpha", 0.05, 0.3)
	viñeta.material.set_shader_parameter("alpha", 0.05)
