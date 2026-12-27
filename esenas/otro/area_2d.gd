extends Area2D

@export var velocidad_iman: float = 900.0
var objetivo = null
func _ready():
	body_entered.connect(on_body_entered)
func _physics_process(delta: float) -> void:
	if objetivo != null:
		global_position = global_position.move_toward(objetivo.global_position, velocidad_iman * delta)

# Señal conectada desde DetectorIman (Area2D)
func on_body_entered(body):
	if body.is_in_group("jugador"):
		objetivo = body
