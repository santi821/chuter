extends Area2D

@export var velocidad = 600.0
var danobala = -1.0   # -1 significa "nadie me dijo cuánto daño hago"

func _ready():
	# Solo usa el daño de la escopeta si el arma no mandó uno propio
	if danobala < 0:
		danobala = Datos.calcular_danoescopeta()
	body_entered.connect(al_chocar)
	get_tree().create_timer(2.0).timeout.connect(queue_free)

func _physics_process(delta):
	position += Vector2.RIGHT.rotated(rotation) * velocidad * delta

func al_chocar(body):
	if body.has_method("recibir_dano"):
		body.recibir_dano(danobala)
	queue_free()
