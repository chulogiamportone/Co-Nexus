extends Control

# Datos de la galería. Rellenar con los recursos correspondientes.
@export var gallery_data: Array[Dictionary] = [
	{"image": preload("uid://cb2ek3q68lkjx"), "text": "Prof. Nicole Busto - Prof Julián Giamportone"},
	{"image": preload("uid://bxxw0mc01r824"), "text": "Descripción del segundo elemento."}
]

var current_index: int = 0

@onready var photo_rect: TextureRect = $GalleryContainer/PhotoRect
@onready var description_label: Label = $DescriptionLabel
@onready var btn_left: TextureButton = $BtnLeft
@onready var btn_right: TextureButton = $BtnRight


func _ready() -> void:
	btn_left.pressed.connect(_on_btn_left_pressed)
	btn_right.pressed.connect(_on_btn_right_pressed)
	
	if gallery_data.size() > 0:
		load_item(0, 0)
	
	update_buttons()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# Reemplazar con la ruta de la escena a la que se debe volver
		get_tree().change_scene_to_file("res://escena_anterior.tscn")

func _on_btn_left_pressed() -> void:
	if current_index > 0:
		current_index -= 1
		load_item(current_index, -1)
		update_buttons()

func _on_btn_right_pressed() -> void:
	if current_index < gallery_data.size() - 1:
		current_index += 1
		load_item(current_index, 1)
		update_buttons()

func update_buttons() -> void:
	btn_left.disabled = (current_index == 0)
	btn_right.disabled = (current_index == gallery_data.size() - 1)

func load_item(index: int, direction: int) -> void:
	description_label.text = gallery_data[index]["text"]
	
	if direction == 0:
		photo_rect.texture = gallery_data[index]["image"]
		return
	
	# Lógica de transición pseudo-3D
	var old_photo: TextureRect = photo_rect.duplicate()
	photo_rect.get_parent().add_child(old_photo)
	
	photo_rect.texture = gallery_data[index]["image"]
	
	# Desplazamiento lateral basado en la dirección (1: Derecha, -1: Izquierda)
	var offset: float = 400.0 * direction 
	var original_pos: Vector2 = photo_rect.position
	
	# Estado inicial de la nueva foto (entra escalada hacia abajo y transparente)
	photo_rect.position.x += offset
	photo_rect.scale = Vector2(0.5, 0.5)
	photo_rect.modulate.a = 0.0
	
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	
	var transition_time: float = 0.6
	
	# Anima la foto vieja (se aleja hacia el fondo, pierde escala y opacidad)
	tween.tween_property(old_photo, "position:x", original_pos.x - offset, transition_time)
	tween.tween_property(old_photo, "scale", Vector2(0.5, 0.5), transition_time)
	tween.tween_property(old_photo, "modulate:a", 0.0, transition_time)
	
	# Anima la foto nueva (viene hacia el frente, escala 1:1 y opacidad total)
	tween.tween_property(photo_rect, "position:x", original_pos.x, transition_time)
	tween.tween_property(photo_rect, "scale", Vector2(1.0, 1.0), transition_time)
	tween.tween_property(photo_rect, "modulate:a", 1.0, transition_time)
	
	# Limpieza de nodo temporal al finalizar la animación
	tween.chain().tween_callback(old_photo.queue_free)
