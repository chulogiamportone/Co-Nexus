extends Control

const CHULETITA = preload("res://GAMES/MRC/Scenes/chuletita.tscn")
@onready var player_select: Control = $PlayerSelect

func _on_play_pressed() -> void:
	player_select.visible=true
	player_select.ejecutar_transicion()


func _on_exit_button_up() -> void:
	GlobalR.goto_scene("res://NEXUS/Scenes/nexus/NEXUS.tscn")
