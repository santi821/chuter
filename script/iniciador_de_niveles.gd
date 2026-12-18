extends Area2D

# A qué escena lleva (se elige en el Inspector)
@export_file("*.tscn") var escena_destino = ""
# Si está activado, ignora la de arriba y lleva al nivel que te toca
@export var ir_al_nivel = false

var activa = false   # no deja entrar hasta que pase un momento

func _ready():
	body_entered.connect(al_entrar)
	await get_tree().create_timer(0.5).timeout   # medio segundo de gracia
	activa = true

func al_entrar(body):
	if not activa or not body.is_in_group("jugador"):
		return
	var destino = escena_destino
	if ir_al_nivel:
		destino = Datos.NIVELES[Datos.nivel_actual]
	print("Puerta ", name, " lleva a: ", destino)
	if destino == "":
		push_error("La puerta " + name + " no tiene escena de destino")
		return
	get_tree().change_scene_to_file.call_deferred(destino)
