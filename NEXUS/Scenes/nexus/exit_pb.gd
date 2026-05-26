extends Area3D

@onready var title: Label = $"../../UILayer/Text/Title"
@onready var text: Control = $"../../UILayer/Text"
@onready var description: Label = $"../../UILayer/Text/Description"

# 1. Creamos una variable para saber si el jugador puede interactuar
var can_interact: bool = false

# 2. Revisamos el input constantemente en _process
func _process(_delta: float) -> void:
	if can_interact and Input.is_action_just_pressed("interact"):
		GlobalR.goto_scene("uid://cyj50xlwlrekh")
# 3. Las señales solo cambian el estado y la interfaz
func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		can_interact = true
		text.visible = true
		title.text = "EXIT? Press E"
		description.text=""

func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		can_interact = false
		text.visible = false
