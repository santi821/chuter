class_name EnemigoData
extends Resource

@export var nombre = "Gato"
@export var vida = 40
@export var velocidad = 60.0
@export var monedas_que_da = 7
@export var peso = 10                        # qué tan seguido aparece (más alto = más seguido)
@export var sprite_frames: SpriteFrames      # opcional: si lo dejas vacío usa el de la escena
@export var material: ShaderMaterial         # opcional: acá va el shader glitch
@export var fantasmas = false                # true = suelta copias rojas
