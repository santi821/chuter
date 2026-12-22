extends Node
const LOBBY = "res://esenas/niveles/lobby.tscn"  # <- reemplazala por la que copiaste
var niveles_superados = 0
func calcular_multiplicador():
	return int(pow(1, niveles_superados))   # 2 elevado a los niveles superados
# Cambiá estas rutas por las de tus niveles, en orden
const NIVELES = [
	"res://esenas/niveles/mapa.tscn",
	"res://esenas/niveles/nivel_2.tscn",
]
var nivel_actual = 0   # posición en la lista NIVELES
signal monedas_cambiaron(diferencia)   # avisa cuánto subió o bajó el dinero
var silencioso = false                 # para cambiar monedas sin mostrar el texto
var monedas = 0:
	set (valor):
		var diferencia = valor - monedas
		monedas = valor
		if diferencia !=0 and not silencioso:
			monedas_cambiaron.emit(diferencia)
var mejoras = {"sandevistan": 0, "vida": 0, "perdigones": 0, "dash": 0, "jabonengel": 1, "danoescopeta": 0, "dineros": 0}   # nivel de cada mejora
const MAXIMOS = {"sandevistan": 5, "vida": 10, "perdigones": 10, "dash": 7, "jabonengel": 10, "danoescopeta": 50, "dineros": 100}
const SLOW_MINIMO = 5.0   # nunca dura menos que esto

func calcular_duracion_slow():
	return max(SLOW_MINIMO, 30.0 - 5.0 * mejoras["sandevistan"])

func calcular_vida_maxima():
	return 100 + 25 * mejoras["vida"]

func calcular_perdigones():
	return 1 + mejoras["perdigones"]

func calcular_espera_dash():
	return 0.8 - 0.1 * mejoras["dash"]
func calcular_jabon_en_gel():
	return 1 + 0.1 * mejoras["jabonengel"]
func calcular_danoescopeta():
	return 10 + 5 * mejoras["danoescopeta"]
# Deja todo como al empezar una partida nueva
func reiniciar():
	nivel_actual = 0
	niveles_superados = 0
	monedas = 0
	for clave in mejoras:
		mejoras[clave] = 0


# Se llama al completar un nivel: sube la dificultad y pasa al siguiente mapa
func terminar_nivel():
	niveles_superados += 1
	nivel_actual = min(nivel_actual + 1, NIVELES.size() - 1)
