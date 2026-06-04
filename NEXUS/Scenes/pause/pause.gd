extends CanvasLayer
var is_paused_activate:=false

@onready var pause: CanvasLayer = $"."


func _ready():
	# 1. ¡ESTO ARREGLA EL INPUT!
	# Fuerza a que este nodo y sus hijos SIEMPRE funcionen, incluso en pausa.
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# 2. ¡ESTO ARREGLA LA CAPA DE DIBUJADO!
	# Forzamos la capa a 100 para que se dibuje por encima de cualquier otro CanvasLayer o nodo.
	layer = 100
	
	# Ocultamos al inicio
	pause.hide()
	

func _input(event):
	if event.is_action_pressed("ui_cancel") and is_paused_activate:
		toggle_pause()

func toggle_pause():
	if get_tree().paused :
		hide()
		get_tree().paused=false
		
	else:
		show()
		get_tree().paused=true
	
func _on_resume_button_pressed():
	get_tree().paused = false
	hide()
	



func _on_exit_pressed() -> void:
	# 1. Fundamental: Despausar el motor ANTES de hacer nada más
	get_tree().paused = false
	is_paused_activate = false
	hide()
	
	# 2. Cambiar de escena de forma segura (diferida)
	# call_deferred le dice a Godot: "Termina de procesar este clic, y en el 
	# siguiente fotograma, cambia la escena". Esto evita cuelgues.
	GlobalR.call_deferred("goto_scene", "res://NEXUS/Scenes/nexus/NEXUS.tscn")
