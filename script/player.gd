extends CharacterBody2D


@onready var label_oleada = $CanvasLayer/LabelOleada
@export var monedas = 0
@onready var label_monedas = $CanvasLayer/LabelMonedas
@export var speed = 150.0
@export var vida_maxima = 100
@export var velocidad_dash = 600.0   # qué tan rápido es el dash
@export var duracion_dash = 0.15     # cuántos segundos dura
@export var espera_dash = 0.8        # segundos entre un dash y otro

var ultima_direccion = "abajo"
var vida = 100
var direccion_dash = Vector2.ZERO    # hacia dónde va el dash
var tiempo_dash = 0.0                # cuánto le queda al dash actual
var tiempo_espera = 0.0              # cuánto falta para poder usarlo otra vez

@onready var sprite = $AnimatedSprite2D
@onready var label = $CanvasLayer/Label
@onready var menu_muerte = $CanvasLayer/MenuMuerte
@onready var boton_reintentar = $CanvasLayer/MenuMuerte/VBoxContainer/BotonReintentar
@onready var boton_salir = $CanvasLayer/MenuMuerte/VBoxContainer/BotonSalir
@export var tiemposlow = false
@onready var Tempo = $Timer
@onready var efectosandevistanimagen = $"../Contenevistan"
const ugh = preload("res://audio/nigaga.mp3")
@onready var audioplayer =$AudioStreamPlayer2D
@onready var escopeta = $escopeta
@onready var menupausa = $CanvasLayer/MenuPausa
func _ready():
	actualizar_monedas()
	Tempo.timeout.connect(_on_timer_timeout)
	vida = vida_maxima
	actualizar_label()
	menu_muerte.hide()
	boton_reintentar.pressed.connect(reintentar)
	boton_salir.pressed.connect(salir)

# Detecta el click derecho (una sola vez por click)
func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		empezar_dash()

# Arranca el dash hacia el mouse, si ya pasó la espera
func empezar_dash():
	if tiempo_espera > 0:
		return
	direccion_dash = global_position.direction_to(get_global_mouse_position())
	tiempo_dash = duracion_dash
	tiempo_espera = espera_dash

func _physics_process(delta):
	tiempo_espera -= delta
	var direction = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	if (Input.is_action_just_pressed("sandevistan") and tiemposlow==false):
		Engine.time_scale = 0.2
		tiemposlow = true
		speed *= 3
		Tempo.start()
		sprite.speed_scale = 3.0
	elif Input.is_action_just_pressed("sandevistan") and tiemposlow:
		speed = 150
		Engine.time_scale = 1.0
		tiemposlow = false
		sprite.speed_scale = 1.0
		Tempo.stop()
	
	if tiempo_dash > 0:
		# Durante el dash se ignoran las teclas
		tiempo_dash -= delta
		direction = direccion_dash
		velocity = direccion_dash * velocidad_dash
	else:
		velocity = direction * speed

	move_and_slide()
	animar(direction)

# Elige la animación según hacia dónde te movés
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
	label.text = "Vida: " + str(max(vida, 0))
	if vida > 35:
		menupausa.vidaalta()

func morir():
	label.hide()             # oculta la vida
	label_monedas.hide()     # oculta las monedas
	menu_muerte.show()
	get_tree().paused = true
	$CanvasLayer/LabelOleada.hide()

func reintentar():
	get_tree().paused = false
	get_tree().reload_current_scene()

func salir():
	get_tree().quit()
func create_afterimage():
	var rastro = Sprite2D.new()
	rastro.texture = sprite.sprite_frames.get_frame_texture(
		sprite.animation, sprite.frame
		)
	efectosandevistanimagen.add_child(rastro)
	rastro.global_position = sprite.global_position 
	rastro.global_rotation = sprite.global_rotation
	rastro.global_scale = sprite.global_scale
	rastro.z_index = - 1
	var twin = create_tween()
	twin.set_parallel(true)
	twin.tween_property(rastro, "modulate:a", 0.0, 0.5)
	twin.tween_property(rastro, "modulate:r", 0.1, 0.5)
	twin.tween_property(rastro, "modulate:g", 1.2, 0.3)
	twin.tween_property(rastro, "modulate:b", 1.5, 1.1)
	twin.chain().tween_callback(rastro.queue_free)
func _on_timer_timeout():
	create_afterimage()
	escopeta.create_afterimage()
func sumar_moneda():
	monedas += 1
	actualizar_monedas()

func actualizar_monedas():
	label_monedas.text = "Monedas: " + str(monedas)
func mostrar_oleada(texto):
	label_oleada.text = texto
