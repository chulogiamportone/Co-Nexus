extends Node3D

@export var radio_distribucion: float = 12.0
@export var altura_imagenes: float = -1.9
@export var ruta_directorio: String = "res://NEXUS/Scenes/hall_of_fame/Hall/"

@export var maximo_pixeles: float = 550.0 
@export var separacion_pixeles: float = 800.0 
@onready var text: Control = $UILayer/Text

@onready var title: Label = $UILayer/Text/Title
@onready var description: Label = $UILayer/Text/Description


func _ready() -> void:
	generar_salon()

func generar_salon() -> void:
	var archivos_datos: Array[String] = obtener_recursos_datos(ruta_directorio)
	var cantidad: int = archivos_datos.size()

	if cantidad == 0:
		push_error("No se encontraron recursos .tres en el directorio.")
		return

	var separacion_metros: float = separacion_pixeles * 0.01
	var angulo_paso: float = separacion_metros / radio_distribucion

	for i in range(cantidad):
		var ruta_recurso: String = ruta_directorio + archivos_datos[i]
		var datos: DatosFama = load(ruta_recurso) as DatosFama
		
		if not datos or not datos.imagen:
			continue

		var sprite: Sprite3D = Sprite3D.new()
		sprite.texture = datos.imagen
		sprite.double_sided = false
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		
		# --- Lógica de Escalado ---
		var ancho_orig = datos.imagen.get_width()
		var alto_orig = datos.imagen.get_height()
		var dimension_mayor = max(ancho_orig, alto_orig)
		
		if dimension_mayor > maximo_pixeles:
			var factor_escala = maximo_pixeles / float(dimension_mayor)
			sprite.scale = Vector3(factor_escala, factor_escala, factor_escala)
		
		# --- Lógica de Posicionamiento ---
		var x: float = cos(i * angulo_paso) * radio_distribucion
		var z: float = sin(i * angulo_paso) * radio_distribucion
		
		sprite.position = Vector3(x, altura_imagenes, z)
		add_child(sprite)
		
		sprite.look_at(Vector3(0, altura_imagenes, 0), Vector3.UP)
		sprite.rotate_y(PI)
		
		# --- Implementación de Área de Interacción ---
		crear_area_interaccion(sprite, datos, ancho_orig, alto_orig)

func crear_area_interaccion(sprite_padre: Sprite3D, datos: DatosFama, ancho: float, alto: float) -> void:
	var area: Area3D = Area3D.new()
	var colision: CollisionShape3D = CollisionShape3D.new()
	var forma: BoxShape3D = BoxShape3D.new()
	
	# Calcula el tamaño físico basado en la resolución y escala del Sprite3D
	# Se añade profundidad (Z) para que el jugador pueda interactuar al acercarse
	var ancho_fisico: float = (ancho * 0.1) * sprite_padre.scale.x
	var alto_fisico: float = (alto * 0.1) * sprite_padre.scale.y
	forma.size = Vector3(ancho_fisico, alto_fisico, 3.0) 
	
	colision.shape = forma
	area.add_child(colision)
	sprite_padre.add_child(area)
	
	# Desplazar la colisión hacia adelante del Sprite3D para detectar al jugador antes de que choque
	colision.position.z = 1.5 
	
	# Conexión de señales pasando los datos del recurso como parámetro
	area.body_entered.connect(_on_jugador_entra.bind(datos))
	area.body_exited.connect(_on_jugador_sale.bind(datos))

func obtener_recursos_datos(ruta: String) -> Array[String]:
	var archivos: Array[String] = []
	var dir = DirAccess.open(ruta)
	
	if dir:
		dir.list_dir_begin()
		var nombre_archivo = dir.get_next()
		while nombre_archivo != "":
			if not dir.current_is_dir() and nombre_archivo.ends_with(".tres"):
				archivos.append(nombre_archivo.replace(".remap", ""))
			nombre_archivo = dir.get_next()
			
	return archivos

# --- Funciones de Respuesta a Interacción ---

func _on_jugador_entra(body: Node3D, datos: DatosFama) -> void:
	if body.name == "Player":
		text.visible=true
		title.text= datos.titulo
		description.text= datos.descripcion
		# Ejemplo conceptual: UILayer.mostrar_info(datos.titulo, datos.descripcion)

func _on_jugador_sale(body: Node3D, _datos: DatosFama) -> void:
	if body.name == "Player":
		# Aquí debes ocultar el UI
		text.visible=false
		# Ejemplo conceptual: UILayer.ocultar_info()
