extends Area2D

@export var velocidad = 600.0
var danobala = 10   # se actualiza en _ready con la mejora de daño

func _ready():
	danobala = Datos.calcular_danoescopeta()   # con paréntesis, para que devuelva el número
	body_entered.connect(al_chocar)
	get_tree().create_timer(2.0).timeout.connect(queue_free)

func _physics_process(delta):
	position += Vector2.RIGHT.rotated(rotation) * velocidad * delta

func al_chocar(body):
	if body.has_method("recibir_dano"):
		body.recibir_dano(danobala)
	queue_free()
