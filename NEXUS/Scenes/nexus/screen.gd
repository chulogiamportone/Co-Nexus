extends Control

const GAMES_DIR = "res://games/"
var available_games: Array[MinigameData] = []
var current_index: int = 0

# Referencias a los nodos de tu escena
@onready var label_creditos = $Creadores/Creditos
@onready var label_descripcion = $Descripcion/Descripcion
@onready var label_titulo =$Game/Titulo
@onready var textura_captura = $Game/Captura
@onready var textura_icono = $Icono
@onready var btn_jugar = $Button
@onready var btn_prev = $TextureButton
@onready var btn_next = $TextureButton2

# Fondo
@onready var texture_rect_bg = $Fondo

func _ready():
	# Aseguramos el color de fondo marrón permanente
	texture_rect_bg.modulate = Color("6b4c3a") # Cambiá el HEX por tu tono exacto de marrón
	
	# Conectar los botones
	btn_prev.pressed.connect(_on_prev_pressed)
	btn_next.pressed.connect(_on_next_pressed)
	btn_jugar.pressed.connect(_on_jugar_pressed)
	
	scan_for_games()
	
	# Si encontramos juegos, mostramos el primero
	if available_games.size() > 0:
		update_ui()
	else:
		print("No se encontraron minijuegos en res://games/")

func scan_for_games():
	var dir = DirAccess.open(GAMES_DIR)
	if dir:
		dir.list_dir_begin()
		var folder_name = dir.get_next()
		while folder_name != "":
			if dir.current_is_dir() and not folder_name.begins_with("."):
				var data_path = GAMES_DIR + folder_name + "/data.tres"
				if FileAccess.file_exists(data_path):
					var game_data = load(data_path) as MinigameData
					if game_data:
						available_games.append(game_data)
			folder_name = dir.get_next()

func update_ui():
	var current_game = available_games[current_index]
	
	# Actualizar textos
	label_titulo.text = current_game.title
	label_descripcion.text = current_game.description
	label_creditos.text = current_game.creators
	
	# Actualizar imágenes
	if current_game.captura:
		textura_captura.texture = current_game.captura
	if current_game.icon:
		textura_icono.texture = current_game.icon
		
	# Activar o desactivar botones según la posición en la lista
	# Desactiva "Prev" si estamos en el primer juego
	btn_prev.disabled = (current_index == 0) 
	# Desactiva "Next" si estamos en el último juego
	btn_next.disabled = (current_index == available_games.size() - 1) 

func _on_prev_pressed():
	if current_index > 0:
		current_index -= 1
		update_ui()

func _on_next_pressed():
	if current_index < available_games.size() - 1:
		current_index += 1
		update_ui()

func _on_jugar_pressed():
	Pause.is_paused_activate=true
	var current_game = available_games[current_index]
	if current_game.game_scene:
		# Lógica para lanzar el minijuego
		get_tree().change_scene_to_packed(current_game.game_scene)
