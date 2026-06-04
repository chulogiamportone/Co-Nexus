extends Control
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D



func _ready() -> void:
	var winner_name = "res://GAMES/MRC/Scenes/cats/" + AudioManager.winner + ".tres"

	
	if ResourceLoader.exists(winner_name):
		animated_sprite_2d.sprite_frames = load(winner_name)
	else:
		push_error("Recurso no encontrado: " + winner_name)
	animated_sprite_2d.play("select")


func _on_exit_pressed() -> void:
	GlobalR.recompensa_MRC=true
	get_tree().change_scene_to_file("res://GAMES/MRC/Scenes/menu.tscn")
