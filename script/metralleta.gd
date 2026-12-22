extends Node2D

@export var bala_escena: PackedScene
@export var apertura = 8.0       # ancho de la dispersión en grados
@export var dano_base = 4.0        # daño propio de la metralleta (Inspector)
@export var cooldown = 0.1       # segundos entre un disparo y otro

var dano = 4                     # daño final, ya con la mejora
var tiempo_disparo = 0.0
var cooldown_real = 0.1

@onready var sprite = $AnimatedSprite2D
@onready var punta = $Punta
const disparo = preload("res://audio/nigados.mp3")
#@onready var audioplayero = $AudioStreamPlayer2D
@onready var jugador = get_parent()

func _ready():

	sprite.play("quieto")
	# Daño propio + el bonus de la mejora de la tienda (sin el daño base de la escopeta)
	dano = dano_base + (Datos.calcular_danoescopeta() - 10)
	sprite.speed_scale = Datos.calcular_jabon_en_gel()
	cooldown_real = cooldown / Datos.calcular_jabon_en_gel()
	sprite.animation_finished.connect(volver_a_quieto)
	print("Daño de la metralleta: ", dano)   # para comprobar

func _process(delta):
	look_at(get_global_mouse_position())
	sprite.flip_v = abs(rotation) > PI / 2
	tiempo_disparo -= delta

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and tiempo_disparo <= 0:
		disparar()
	if jugador.ultima_direccion == "arriba":
		sprite.z_index = -2
	else:
		sprite.z_index = 4

func disparar():
	tiempo_disparo = cooldown_real
	
	sprite.play("disparando")

	var cantidad = Datos.calcular_perdigones()
	for i in range(cantidad):
		var bala = bala_escena.instantiate()
		bala.global_position = punta.global_position
		var desvio = 0.0
		if cantidad > 1:
			desvio = deg_to_rad(randf_range(-apertura / 2, apertura / 2))
		bala.rotation = rotation + desvio
		bala.danobala = dano   # le manda SU daño a la bala
		bala.velocidad *= randf_range(0.9, 1.1)
		get_tree().current_scene.add_child(bala)

func volver_a_quieto():
	sprite.play("quieto")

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
