extends Node
var is_race_start:=true
var winner: bool=false
var time_race:int=0
var time_player:int=0

var target_scene_path: String = ""

var recompensa_HBR:=false
var recompensa_MRC:=false

func goto_scene(path: String) -> void:
	target_scene_path = path
	get_tree().change_scene_to_file("res://NEXUS/Scenes/load/load_scene.tscn")

func restart()->void:
	is_race_start=true
	winner=false
	time_race=0
	time_player=0
