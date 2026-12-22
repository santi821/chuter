extends CanvasLayer

var label = Label.new()   # el texto en pantalla (se crea por código)
var tiempo = 0.0          # cuánto falta para refrescar el texto

# Prepara el panel al abrir el juego
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS   # anda aunque esté en pausa
	layer = 100                               # se dibuja arriba de todo
	label.position = Vector2(10, 40)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)
	hide()
	# Le pide a Godot que mida los tiempos de dibujado
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)

# F3 muestra u oculta el panel
func _input(event):
	if event is InputEventKey and event.keycode == KEY_F3 and event.pressed and not event.echo:
		visible = not visible

# Actualiza los datos 4 veces por segundo
func _process(delta):
	tiempo -= delta
	if not visible or tiempo > 0:
		return
	tiempo = 0.25

	var vista = get_viewport().get_viewport_rid()
	var fps = Engine.get_frames_per_second()
	var cpu = (Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000
	var gpu = RenderingServer.viewport_get_measured_render_time_gpu(vista)
	var ram = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0       # bytes a MB
	var vram = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0

	label.text = "FPS: %d\n" % fps
	label.text += "CPU: %.2f ms  (%s)\n" % [cpu, OS.get_processor_name()]
	label.text += "GPU: %.2f ms  (%s)\n" % [gpu, RenderingServer.get_video_adapter_name()]
	label.text += "RAM del juego: %.1f MB\n" % ram
	label.text += "Memoria de video: %.1f MB" % vram
