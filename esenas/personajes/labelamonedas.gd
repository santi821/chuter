extends Label

var mostrado = 0
@export var bajada = 20.0                    # cuánto baja antes de volar al contador
@export var offset_inicio = Vector2(0, 40)
var destino = global_position + Vector2(size.x + 20, 0) #esta es la parte derecha del label donde esta la guita
func _ready():
	mostrado = Datos.monedas
	text = "Dinero: " + "$" + str(mostrado)
	Datos.monedas_cambiaron.connect(_on_monedas_cambiaron)

func _on_monedas_cambiaron(diferencia):
	var texto = Label.new()
	texto.text = ("+" if diferencia > 0 else "-") + str(abs(diferencia))
	texto.modulate = Color.YELLOW if diferencia > 0 else Color.RED
	get_parent().add_child(texto)

	var inicio = destino + offset_inicio
	texto.global_position = inicio

	var twin = create_tween()
	twin.set_ignore_time_scale(true)
	twin.tween_property(texto, "global_position", inicio + Vector2(0, bajada), 0.25).set_ease(Tween.EASE_OUT)
	twin.tween_property(texto, "size", 1, 1.2)
	twin.tween_interval(0.4)
	twin.tween_property(texto, "global_position", destino, 0.2).set_ease(Tween.EASE_IN)
	twin.parallel().tween_property(texto, "modulate:a", 0.0, 0.3)
	twin.tween_callback(func():
		mostrado += diferencia
		text = "Dinero: " + "$" + str(mostrado)
		texto.queue_free())
