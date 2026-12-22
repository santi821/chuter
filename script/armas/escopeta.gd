extends Node2D

@export var bala_escena: PackedScene
@export var apertura = 30.0   # ancho de la dispersión en grados
@export var dano = 10
var puede_disparar = true

@onready var sprite = $AnimatedSprite2D
@onready var punta = $Punta
const disparo = preload("res://audio/nigados.mp3")
@onready var audioplayero = $AudioStreamPlayer2D
@onready var jugador = get_parent()

func _ready():
	audioplayero.stream = disparo
	sprite.play("quieto")
	dano = Datos.calcular_danoescopeta()
	sprite.speed_scale = Datos.calcular_jabon_en_gel()
	sprite.animation_finished.connect(volver_a_quieto)

func _process(_delta):
	look_at(get_global_mouse_position())
	sprite.flip_v = abs(rotation) > PI / 2

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and puede_disparar:
		disparar()
	if jugador.ultima_direccion == "arriba":
		sprite.z_index = -2
	else:
		sprite.z_index = 4

func disparar():
	audioplayero.play()
	puede_disparar = false
	sprite.play("disparando")

	var cantidad = Datos.calcular_perdigones()
	for i in range(cantidad):
		var bala = bala_escena.instantiate()
		bala.global_position = punta.global_position
		var desvio = 0.0
		if cantidad > 1:
			desvio = deg_to_rad(randf_range(-apertura / 2, apertura / 2))
		bala.rotation = rotation + desvio
		bala.danobala = dano
		bala.velocidad *= randf_range(0.9, 1.1)   # no salen todas igual de rápido
		get_tree().current_scene.add_child(bala)

func volver_a_quieto():
	sprite.play("quieto")
	puede_disparar = true

func create_afterimage():
	var rastro = Sprite2D.new()
	rastro.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	jugador.efectosandevistanimagen.add_child(rastro)
	rastro.global_position = sprite.global_position
	rastro.global_rotation = sprite.global_rotation
	rastro.global_scale = sprite.global_scale
	rastro.flip_h = sprite.flip_h
	rastro.flip_v = sprite.flip_v
	rastro.centered = sprite.centered
	rastro.offset = sprite.offset
	rastro.z_index = -3
	var twin = create_tween()
	twin.set_parallel(true)
	twin.tween_property(rastro, "modulate:a", 0.0, 0.5)
	twin.tween_property(rastro, "modulate:r", 0.1, 0.5)
	twin.tween_property(rastro, "modulate:g", 1.2, 0.3)
	twin.tween_property(rastro, "modulate:b", 1.5, 1.1)
	twin.chain().tween_callback(rastro.queue_free)
