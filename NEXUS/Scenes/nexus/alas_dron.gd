extends Node

@onready var anim_player = $AnimationPlayer

func _ready():
	# 1. Iniciamos la animación
	anim_player.play("Scene")
	
	# 2. Forzamos que arranque desde el segundo 2 inmediatamente
	anim_player.seek(2.5, true)

# 3. Creamos esta función que la propia animación ejecutará
func reiniciar_bucle():
	anim_player.seek(2.5, true)
