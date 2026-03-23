extends MeshInstance3D

func _ready():
	# Accedemos al viewport
	var viewport = $"../../SubViewport"
	
	# Obtenemos la textura del viewport
	var view_tex = viewport.get_texture()
	
	# Accedemos al material de la malla (suponiendo que está en el slot 0)
	var material = get_surface_override_material(0)
	
	# Asignamos la textura al canal Albedo
	mesh.material.albedo_texture = view_tex
	
