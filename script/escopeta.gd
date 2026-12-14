extends Node2D

@export var bala_escena: PackedScene

var puede_disparar = true

@onready var sprite = $AnimatedSprite2D
@onready var punta = $Punta
const disparo = preload("res://audio/nigados.mp3")
@onready var audioplayero = $AudioStreamPlayer2D

func _ready():
	audioplayero.stream = disparo
	sprite.play("quieto")
	sprite.animation_finished.connect(volver_a_quieto)

func _process(delta):
	look_at(get_global_mouse_position())
	sprite.flip_v = abs(rotation) > PI / 2

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and puede_disparar:
		disparar()

func disparar():
	audioplayero.play()
	puede_disparar = false
	sprite.play("disparando")

	var bala = bala_escena.instantiate()
	bala.global_position = punta.global_position
	bala.rotation = rotation
	get_tree().current_scene.add_child(bala)

func volver_a_quieto():
	sprite.play("quieto")
	puede_disparar = true
