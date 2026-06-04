extends Control

@onready var video_stream_player: VideoStreamPlayer = $VideoStreamPlayer


func _on_video_stream_player_finished() -> void:
	GlobalR.goto_scene("uid://cyj50xlwlrekh")



func _on_button_pressed() -> void:
	GlobalR.goto_scene("uid://cyj50xlwlrekh")
