extends Area2D




func _ready():
	body_entered.connect(al_entrar)   # conecta la señal con tu función

# "body" es el nodo que entró al área
func al_entrar(body):
	if body.is_in_group("jugador"):   # revisa que sea el jugador
		print("El jugador entró")     # acá va lo que querés que pase
