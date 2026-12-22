extends Area2D

# A qué escena lleva (se elige en el Inspector)
@export_file("*.tscn") var escena_destino = "res://esenas/otro/tienda.tscn"
# Si está activado, ignora la de arriba y lleva al nivel que te toca
@export var ir_al_nivel = false
@export var istienda = false
var tiendabierta = false
var target_body = null
var activa = true   # no deja entrar hasta que pase un momento

func _ready():
	body_exited.connect(on_body_exited)
	body_entered.connect(al_entrar)
	await get_tree().create_timer(0.5).timeout   # medio segundo de gracia
	activa = true
func _physics_process(_delta):
	if target_body == null:
		return
	var destino = escena_destino
	if Input.is_action_just_pressed("interactuar") and ir_al_nivel:
		destino = Datos.NIVELES[Datos.nivel_actual]
		get_tree().change_scene_to_file.call_deferred(destino)
	elif Input.is_action_just_pressed("interactuar") and tiendabierta:
		$"../TiendaLayer".hide()
		$"../jugador".desactivarelcodigorigga()
		tiendabierta = false
	elif Input.is_action_just_pressed("interactuar") and istienda and not tiendabierta:
		$"../TiendaLayer".show()
		$"../jugador".activarelcodigorigga()
		tiendabierta = true
func al_entrar(body):
	if body.is_in_group("jugador"):
		target_body = body
	#if not activa or not body.is_in_group("jugador"):
	#	return
	#var destino = escena_destino
	#if ir_al_nivel:
	#	destino = Datos.NIVELES[Datos.nivel_actual]
	
	#get_tree().change_scene_to_file.call_deferred(destino)
func on_body_exited(body):
	if body == target_body:
		target_body = null
		$"../TiendaLayer".hide()
