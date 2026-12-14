extends Control

@onready var panel = $Panel # un VBOXCOntainer o los gridcontainers
var rng = RandomNumberGenerator.new()
# @onready var jugador = $"../Jugador"

var objetos: Array[Dictionary] = [
	{
		"name": "Mejora Sandevistinaria",
		"rareza": "rara",
		"description": "+ 1 segundo de duración al sandevistan"
	},
	{
		"name": "Estimulante",
		"rareza": "comun",
		"description": "regenera 30 puntos de vida"
	},
	{
		"name": "Modificación del Doctor Nefario",
		"rareza": "rara",
		"description": "La escopeta dispara una bala mas"
	},
	{
		"name": "Jabon en gel",
		"rareza": "poco comun",
		"description": "La escopeta recarga un 10% mas rapido (acumulable)"
	}
 ]
var botones: Array[Button] = []
var slots: Array[Dictionary] = []
var objetos_mostrados: Array = [null, null, null]
func _ready():
	for hijo in panel.get_children():
		if hijo is Button:
			botones.append(hijo)

	for i in botones.size():
		var boton = botones[i]
		slots.append({
			"nombre": boton.get_node("NombreLabel"),
			"rareza": boton.get_node("RarezaLabel"),
			"descripcion": boton.get_node("DescripcionLabel"),
		})
		boton.pressed.connect(_on_boton_pressed.bind(i))
	print("botones encontrados: ", botones.size())
	for i in botones.size():
		mostrar_objeto(i, objetos[i])

func mostrar_objeto(indice: int, objeto: Dictionary):
	objetos_mostrados[indice] = objeto
	slots[indice]["nombre"].text = objeto["name"]
	slots[indice]["rareza"].text = objeto["rareza"]
	slots[indice]["descripcion"].text = objeto["description"]

func _on_boton_pressed(indice: int):
	var objeto = objetos_mostrados[indice]
	print("elegiste: ", objeto["name"])
