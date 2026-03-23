extends Node3D

@onready var area = $AreaAccion
@onready var ui_layer = $UILayer
@onready var sub_viewport = $SubViewport
@onready var screen_ui = $SubViewport/Screen
@onready var player = $Player

# --- Referencias del Hámster ---
@onready var hamster_root = $Recompensa1 
@onready var hamster_ball = $Recompensa1/hamster_ball 
@onready var hamster_visual = $Recompensa1/hamster # El modelo visual y animación
@onready var hamster_camera = $Recompensa1/hamster_ball/CameraRig/Camera3D

var is_near_tv = false
var is_using_screen = false
var is_hamster_active = false 

func _ready():
	ui_layer.hide()
	activar_jugador_principal()

func _input(event):
	if is_near_tv and event.is_action_pressed("interact"):
		if not is_using_screen:
			enter_screen()
		else:
			exit_screen()
			
	if is_using_screen and event.is_action_pressed("ui_cancel"):
		exit_screen()

	# Cambio de personaje
	if not is_using_screen and event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		is_hamster_active = !is_hamster_active
		if is_hamster_active:
			activar_hamster()
		else:
			activar_jugador_principal()

func enter_screen():
	is_using_screen = true
	ui_layer.show()
	screen_ui.reparent(ui_layer, false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if is_hamster_active:
		# Congelamos el hámster mientras usa la PC
		if hamster_ball:
			hamster_ball.set_physics_process(false)
			hamster_ball.freeze = true
		if hamster_visual:
			hamster_visual.set_process(false)
	else:
		player.process_mode = Node.PROCESS_MODE_DISABLED

func exit_screen():
	is_using_screen = false
	ui_layer.hide()
	screen_ui.reparent(sub_viewport, false)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	if is_hamster_active:
		# Descongelamos el hámster al salir de la PC
		if hamster_ball:
			hamster_ball.freeze = false
			hamster_ball.sleeping = false
			hamster_ball.set_physics_process(true)
		if hamster_visual:
			hamster_visual.set_process(true)
	else:
		player.process_mode = Node.PROCESS_MODE_INHERIT

# --- Funciones de control de personajes ---

func activar_jugador_principal():
	# 1. Activamos al jugador principal
	player.process_mode = Node.PROCESS_MODE_INHERIT
	var cameras = player.find_children("*", "Camera3D")
	if cameras.size() > 0:
		cameras[0].make_current()
		
	# 2. Le avisamos al hámster que ya no está activo
	if hamster_ball:
		hamster_ball.is_active = false
	if hamster_visual:
		hamster_visual.set_process(false)

func activar_hamster():
	# 1. Le avisamos al hámster que tome el control
	if hamster_ball:
		hamster_ball.is_active = true
	if hamster_visual:
		hamster_visual.set_process(true)
		
	# 2. Cambiamos la cámara
	if hamster_camera:
		hamster_camera.make_current()
		
	# 3. Congelamos al jugador humano
	player.process_mode = Node.PROCESS_MODE_DISABLED
# --- Señales del Area3D ---

func _on_area_accion_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		is_near_tv = true

func _on_area_accion_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		is_near_tv = false
