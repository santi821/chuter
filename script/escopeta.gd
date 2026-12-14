extends Node2D

@export var bala_escena: PackedScene

var puede_disparar = true

@onready var sprite = $AnimatedSprite2D
@onready var punta = $Punta
const disparo = preload("res://audio/nigados.mp3")
@onready var audioplayero = $AudioStreamPlayer2D
@onready var jugador = get_parent()
func _ready():
	audioplayero.stream = disparo
	sprite.play("quieto")
	sprite.animation_finished.connect(volver_a_quieto)

func _process(delta):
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

	var bala = bala_escena.instantiate()
	bala.global_position = punta.global_position
	bala.rotation = rotation
	get_tree().current_scene.add_child(bala)

func volver_a_quieto():
	sprite.play("quieto")
	puede_disparar = true
func create_afterimage():
	var rastro = Sprite2D.new()
	rastro.texture = sprite.sprite_frames.get_frame_texture(
		sprite.animation, sprite.frame
		)
	jugador.efectosandevistanimagen.add_child(rastro)	
	rastro.global_position = sprite.global_position
	rastro.global_rotation = sprite.global_rotation
	rastro.global_scale = sprite.global_scale
	rastro.flip_h = sprite.flip_h
	rastro.flip_v = sprite.flip_v              # las armas suelen voltearse al apuntar a la izquierda
	rastro.centered = sprite.centered
	rastro.offset = sprite.offset
	rastro.z_index = - 3
	var twin = create_tween()
	twin.set_parallel(true)
	twin.tween_property(rastro, "modulate:a", 0.0, 0.5)
	twin.tween_property(rastro, "modulate:r", 0.1, 0.5)
	twin.tween_property(rastro, "modulate:g", 1.2, 0.3)
	twin.tween_property(rastro, "modulate:b", 1.5, 1.1)
	twin.chain().tween_callback(rastro.queue_free)
