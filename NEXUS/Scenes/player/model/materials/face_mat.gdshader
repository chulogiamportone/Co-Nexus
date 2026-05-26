shader_type spatial;

uniform sampler2D face_texture : filter_nearest, repeat_disable;
uniform float intensity = 1.5;

// --- NUEVOS CONTROLES DE COLOR ---
// Al poner ": source_color", Godot te dará un selector de color en el Inspector.
uniform vec3 eye_color : source_color = vec3(0.0, 1.0, 0.0); // Por defecto verde
uniform vec3 background_color : source_color = vec3(0.1, 0.1, 0.1); // Por defecto gris oscuro

uniform vec2 screen_red_offset = vec2(0.0);
uniform vec2 screen_green_offset = vec2(0.0);
uniform vec2 screen_blue_offset = vec2(0.0);

uniform float pixel_size = 20.0;

void fragment() {
	vec2 scaled_uv = round(UV * pixel_size) / pixel_size;
	
	// Tu código original invierte los colores de la textura (1.0 - textura)
	// Asumimos que donde esto da 1.0, son los ojos.
	float face_red = 1.0 - texture(face_texture, screen_red_offset + scaled_uv).x;
	float face_green = 1.0 - texture(face_texture, screen_green_offset + scaled_uv).x;
	float face_blue = 1.0 - texture(face_texture, screen_blue_offset + scaled_uv).x;
	
	vec2 grid_2d = sin(fract(UV * pixel_size + 0.5) * 3.14);
	float grid = grid_2d.x * grid_2d.y;
	grid = grid * 0.6 + 0.4;
	
	ALBEDO = vec3(0.0);
	SPECULAR = 0.25;
	ROUGHNESS = 0.45;
	
	// 1. Agrupamos la máscara de los ojos (manteniendo tu efecto de offset/aberración)
	vec3 face_mask = vec3(face_red, face_green, face_blue);
	
	// 2. Aplicamos el color de los ojos a la máscara
	vec3 eyes = face_mask * eye_color;
	
	// 3. Calculamos dónde "NO" hay ojos para poder pintar el fondo.
	// Sumamos los canales para saber si hay algún pixel de ojo dibujado ahí.
	float is_eye = clamp(face_red + face_green + face_blue, 0.0, 1.0);
	
	// Pintamos el fondo solo donde "is_eye" es 0
	vec3 bg = background_color * (1.0 - is_eye);
	
	// 4. Sumamos los ojos y el fondo, y aplicamos la grilla y la intensidad final
	EMISSION = (eyes + bg) * grid * intensity;
}