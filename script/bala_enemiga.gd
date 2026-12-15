extends Area2D



@export var velocidad = 250.0    # lenta para poder esquivarla
@export var dano = 10
@export var tiempo_vida = 3.0    # segundos hasta que desaparece
@onready var balasprite = $Sprite2Der

var direccion = Vector2.ZERO     # se fija al disparar y no cambia más

func _ready():
	body_entered.connect(al_chocar)
	get_tree().create_timer(tiempo_vida, false).timeout.connect(queue_free)

# Avanza siempre en la misma dirección
func _physics_process(delta):
	balasprite.rotation += deg_to_rad(90	) * delta
	position += direccion * velocidad * delta

func al_chocar(body):
	if body.is_in_group("jugador"):
		body.recibir_dano(dano)
		queue_free()
	elif not body.has_method("recibir_dano"):
		queue_free()   # es una pared (los enemigos los atraviesa)
