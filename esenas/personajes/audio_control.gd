extends Node

var bus := AudioServer.get_bus_index("Musica")
var mezcla := 0.0  # 0 = normal, 1 = Sandevistan
var tween_audio: Tween

func activar():
	cambiar_a(1.0)

func desactivar():
	cambiar_a(0.0)

func cambiar_a(destino: float):
	if tween_audio:
		tween_audio.kill()  # frena la transición anterior
	tween_audio = create_tween()
	tween_audio.set_ignore_time_scale(true)
	tween_audio.tween_method(aplicar, mezcla, destino, 0.3)

func aplicar(valor: float):
	mezcla = valor
	var pitch: AudioEffectPitchShift = AudioServer.get_bus_effect(bus, 0)
	var reverb: AudioEffectReverb = AudioServer.get_bus_effect(bus, 1)
	pitch.pitch_scale = lerp(1.0, 0.85, valor)
	reverb.wet = lerp(0.0, 1.0, valor)
	AudioServer.set_bus_volume_db(bus, lerp(0.0, -7.0, valor))
