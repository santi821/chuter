extends Area2D

@export var velocidad = 600.0
@export var danobala = 0

func _ready():
	body_entered.connect(al_chocar)
	get_tree().create_timer(2.0).timeout.connect(queue_free)

func _physics_process(delta):
	position += Vector2.RIGHT.rotated(rotation) * velocidad * delta

func al_chocar(body):
	if body.has_method("recibir_dano"):
		body.recibir_dano(danobala)
	queue_free()
