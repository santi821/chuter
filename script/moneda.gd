extends Area2D


var valor = 1   # cuántas monedas da; lo fija el enemigo al soltarla

func _ready():
	add_to_group("moneda")   # para que el generador sepa cuántas quedan
	body_entered.connect(al_tocar)
	$Area2D.body_entered.connect(on_body_entered)

func al_tocar(body):
	if body.is_in_group("jugador"):
		body.sumar_moneda(valor)
		queue_free()
@export var velocidad_iman: float = 900.0
var objetivo = null
func _physics_process(delta: float) -> void:
	if objetivo != null:
		global_position = global_position.move_toward(objetivo.global_position, velocidad_iman * delta)

# Señal conectada desde DetectorIman (Area2D)
func on_body_entered(body):
	if body.is_in_group("jugador"):
		objetivo = body
