class_name Winner extends Control
@onready var player_img: TextureRect = $TextureRect/TextureRect/PlayerImg
@onready var label_winner: Label = $TextureRect/TextureRect/PlayerImg/TextureRect/LabelWinner
@onready var label_time: Label = $TextureRect/TextureRect/PlayerImg/TextureRect/LabelTime
var DATA = preload("uid://dcrjhswk20e0p")



func _ready() -> void:
	print(GlobalR.winner)
	if GlobalR.winner:
		player_img.texture=preload("res://GAMES/HBR/assets/HAMSTER NEGRO1.png")
		label_winner.text="Player 2 Winner"
	else:
		player_img.texture=preload("res://GAMES/HBR/assets/HAMSTER MARRON1.png")
		label_winner.text="Player 1 Winner"
	label_time.text="RECORD "+str(GlobalR.time_player)+" seg"
	
func _on_texture_button_pressed() -> void:
	GlobalR.time_player=0
	GlobalR.time_race=0
	GlobalR.restart()
	GlobalR.recompensa_HBR=true
	get_tree().change_scene_to_file("res://NEXUS/Scenes/nexus/NEXUS.tscn")
	queue_free()
