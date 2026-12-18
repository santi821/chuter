extends Area2D

# A qué escena lleva (se elige en el Inspector)
@export_file("*.tscn") var escena_destino = ""
# Si está activado, ignora la de arriba y lleva al nivel que te toca
@export var ir_al_nivel = false

func _ready():
	body_entered.connect(al_entrar)

func al_entrar(body):
	if not body.is_in_group("jugador"):
		return
	var destino = escena_destino
	if ir_al_nivel:
		destino = Datos.NIVELES[Datos.nivel_actual]
	get_tree().change_scene_to_file.call_deferred(destino)
