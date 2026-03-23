extends Node
var is_race_start:=true
var winner: bool=false
var time_race:int=0
var time_player:int=0


func restart()->void:
	is_race_start=true
	winner=false
	time_race=0
	time_player=0
