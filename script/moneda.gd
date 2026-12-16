extends Area2D

var valor = 1   # cuántas monedas da; lo fija el enemigo al soltarla

func _ready():
	add_to_group("moneda")   # para que el generador sepa cuántas quedan
	body_entered.connect(al_tocar)

func al_tocar(body):
	if body.is_in_group("jugador"):
		body.sumar_moneda(valor)
		queue_free()
