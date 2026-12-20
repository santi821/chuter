extends RichTextLabel

var mostrado = 0
var textotamano = 16
@export var bajada = 20.0                    # cuánto baja antes de volar al contador
@export var offset_inicio = Vector2(0, 40)   # dónde nace el texto, respecto al destino

func _ready():
	mostrado = Datos.monedas
	gato(16)
	Datos.monedas_cambiaron.connect(_on_monedas_cambiaron)

func _on_monedas_cambiaron(diferencia):
	var texto = Label.new()
	texto.text = ("+" if diferencia > 0 else "-") + str(abs(diferencia))
	texto.modulate = Color.YELLOW if diferencia > 0 else Color.RED
	get_parent().add_child(texto)

	var destino = global_position + Vector2(get_content_width(), 0)   # parte derecha del texto, donde está la guita
	var inicio = destino + offset_inicio
	texto.global_position = inicio

	var twin = create_tween()
	twin.set_ignore_time_scale(true)
	twin.tween_property(texto, "global_position", inicio + Vector2(0, bajada), 0.25).set_ease(Tween.EASE_OUT)
	twin.tween_interval(0.4)
	twin.tween_property(texto, "global_position", destino, 0.2).set_ease(Tween.EASE_IN)
	twin.parallel().tween_property(texto, "modulate:a", 0.0, 0.2)
	twin.tween_callback(func():
		mostrado += diferencia
		texto.queue_free())
	twin.tween_method(gato, 16, 32, 0.05)
	twin.tween_method(gato, 32, 16, 0.05)

func gato(cantidadgato):
	textotamano = cantidadgato
	text = "Dinero: [font_size=" + str(int(textotamano)) + "]$" + str(mostrado) + "[/font_size]"
