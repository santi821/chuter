extends Button

const LOBBY = "res://esenas/niveles/lobby.tscn"



func _on_pressed() -> void:
	Datos.reiniciar()
	get_tree().change_scene_to_file("res://esenas/niveles/lobby.tscn")
