extends RigidBody3D
@onready var recompensa_2: RigidBody3D = $"."
#func _ready() -> void:
	#recompensa_2.set_deferred("disabled", true)
	
func _process(delta: float) -> void:
	if GlobalR.recompensa_MRC:
		#recompensa_2.set_deferred("disabled", false)
		visible=true
		GlobalR.recompensa_MRC=false
