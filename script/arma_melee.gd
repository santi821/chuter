extends Node2D

@export var dano = 20               # daño de cada golpe
@export var duracion_ataque = 0.3   # cuánto dura el golpe (segundos)
@export var espera_ataque = 0.3     # descanso después de atacar

var puede_atacar = true
var atacando = false
var golpeados = []                  # enemigos ya golpeados en este ataque

@onready var sprite = $AnimatedSprite2D
@onready var hitbox = $Hitbox
@onready var jugador = get_parent()

func _ready():
	# Fuerza el loop apagado, por si quedó activado en el editor
	if sprite.sprite_frames.has_animation("atacar"):
		sprite.sprite_frames.set_animation_loop("atacar", false)
	else:
		push_error("Falta la animación 'atacar' en el AnimatedSprite2D")
	sprite.play("quieto")
	hitbox.monitoring = false

func _process(_delta):
	if not atacando:
		look_at(get_global_mouse_position())
		sprite.flip_v = abs(rotation) > PI / 2
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and puede_atacar:
		atacar()

func _physics_process(_delta):
	if not atacando:
		return
	for body in hitbox.get_overlapping_bodies():
		if body in golpeados or body.is_in_group("jugador"):
			continue
		
		if body.has_method("recibir_dano"):
			golpeados.append(body)
			body.recibir_dano(dano)

func atacar():
	puede_atacar = false
	atacando = true
	golpeados.clear()
	hitbox.monitoring = true
	sprite.play("atacar")

	# El ataque termina por tiempo, aunque la animación falle
	await get_tree().create_timer(duracion_ataque, false).timeout
	atacando = false
	hitbox.monitoring = false
	sprite.play("quieto")

	await get_tree().create_timer(espera_ataque, false).timeout
	puede_atacar = true
