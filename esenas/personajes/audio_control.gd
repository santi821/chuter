extends Node

var bus := AudioServer.get_bus_index("Musica")
var mezcla := 0.0  # 0 = normal, 1 = Sandevistan

func activar():
	cambiar_a(1.0)

func desactivar():
	cambiar_a(0.0)

func cambiar_a(destino: float):
	var tween := create_tween()
	tween.set_speed_scale(1.0 / Engine.time_scale)
	tween.tween_method(aplicar, mezcla, destino, 0.3)

func aplicar(valor: float):
	mezcla = valor
	var pitch: AudioEffectPitchShift = AudioServer.get_bus_effect(bus, 0)
	var reverb: AudioEffectReverb = AudioServer.get_bus_effect(bus, 1)
	pitch.pitch_scale = lerp(1.0, 0.85, valor)
	reverb.wet = lerp(0.0, 1.0, valor)
	AudioServer.set_bus_volume_db(bus, lerp(0.0, -7.0, valor))
