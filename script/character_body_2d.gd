extends CharacterBody2D

@export var speed = 150.0
@export var vida_maxima = 100

var ultima_direccion = "abajo"
var vida = 100

@onready var sprite = $AnimatedSprite2D
@onready var label = $CanvasLayer/Label
@onready var menu_muerte = $CanvasLayer/MenuMuerte
@onready var boton_reintentar = $CanvasLayer/MenuMuerte/VBoxContainer/BotonReintentar
@onready var boton_salir = $CanvasLayer/MenuMuerte/VBoxContainer/BotonSalir

func _ready():
	vida = vida_maxima
	actualizar_label()
	menu_muerte.hide()
	boton_reintentar.pressed.connect(reintentar)
	boton_salir.pressed.connect(salir)

func _physics_process(delta):
	var direction = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	velocity = direction * speed
	move_and_slide()

	if direction == Vector2.ZERO:
		sprite.play("quieto para " + ultima_direccion)
	elif abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			ultima_direccion = "derecha"
			sprite.play("correr derecha")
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

func actualizar_label():
	label.text = "Vida: " + str(max(vida, 0))

func morir():
	menu_muerte.show()
	get_tree().paused = true

func reintentar():
	get_tree().paused = false
	get_tree().reload_current_scene()

func salir():
	get_tree().quit()
