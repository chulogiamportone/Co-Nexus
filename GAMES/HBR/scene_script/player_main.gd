extends Node3D
@onready var hamster_ball: PlayerLobby = $hamster_ball

#func _ready() -> void:
	#hamster_ball.set_deferred("disabled", true)

func _process(_delta: float) -> void:
	if GlobalR.recompensa_HBR:
		#hamster_ball.set_deferred("disabled", false)
		visible=true
		GlobalR.recompensa_HBR=false
