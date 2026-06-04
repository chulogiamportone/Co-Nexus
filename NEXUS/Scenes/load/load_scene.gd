extends Control

@onready var progress_bar: TextureProgressBar = $TextureRect/ProgressBar
@onready var continue_button: Button = $ContinueButton
@onready var label: Label = $Label

var progress: Array = []
var loading_status: int

func _ready() -> void:
	# 1. Liberar y hacer visible el cursor del sistema
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	continue_button.hide()
	
	# 2. Conectar la señal del botón por código para evitar errores de interfaz
	if not continue_button.pressed.is_connected(_on_continue_button_pressed):
		continue_button.pressed.connect(_on_continue_button_pressed)

	# 3. Reemplaza 'target_scene_path' por el nombre exacto de la variable en tu GlobalR
	var request_error = ResourceLoader.load_threaded_request(GlobalR.target_scene_path)
	if request_error != OK:
		print("Error crítico al solicitar la carga de la escena.")
		set_process(false)

func _process(_delta: float) -> void:
	loading_status = ResourceLoader.load_threaded_get_status(GlobalR.target_scene_path, progress)
	
	match loading_status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			progress_bar.value = progress[0] * 100
			label.text=str(int(progress[0] * 100))+"%"
		
		ResourceLoader.THREAD_LOAD_LOADED:
			progress_bar.value = 100
			set_process(false)
			continue_button.show()
		
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			print("Error: Fallo al cargar el recurso.")
			set_process(false)

func _on_continue_button_pressed() -> void:
	# 4. Ocultar o capturar el cursor nuevamente antes de cambiar de escena
	# Utiliza MOUSE_MODE_CAPTURED si es un juego en 3D/primera persona, o HIDDEN si solo debe ocultarse.
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN 
	
	var loaded_scene: PackedScene = ResourceLoader.load_threaded_get(GlobalR.target_scene_path)
	get_tree().change_scene_to_packed(loaded_scene)
