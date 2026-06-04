shader_type spatial;

uniform sampler2D face_texture : filter_nearest, repeat_disable;
uniform float intensity = 1.5;

uniform vec3 eye_color : source_color = vec3(0.0, 1.0, 0.0);
uniform vec3 background_color : source_color = vec3(0.1, 0.1, 0.1);

// Escala y posición
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);

uniform vec2 screen_red_offset = vec2(0.0);
uniform vec2 screen_green_offset = vec2(0.0);
uniform vec2 screen_blue_offset = vec2(0.0);

uniform float pixel_size = 20.0; 

void fragment() {
	// CORRECCIÓN CLAVE: Restamos 0.5 para mover el pivote al centro,
	// aplicamos la escala, y sumamos 0.5 para devolverlo a su lugar.
	vec2 centered_uv = (UV - vec2(0.5)) * uv_scale + vec2(0.5) + uv_offset;
	
	// Aplicamos el pixelado sobre las coordenadas ya centradas
	vec2 scaled_uv = round(centered_uv * pixel_size) / pixel_size;
	
	// Limitador estricto: evita que se repita la textura si te pasás de escala
	float in_bounds = step(0.0, scaled_uv.x) * step(scaled_uv.x, 1.0) * step(0.0, scaled_uv.y) * step(scaled_uv.y, 1.0);
	
	float face_red = 1.0 - texture(face_texture, screen_red_offset + scaled_uv).x;
	float face_green = 1.0 - texture(face_texture, screen_green_offset + scaled_uv).x;
	float face_blue = 1.0 - texture(face_texture, screen_blue_offset + scaled_uv).x;
	
	vec2 grid_2d = sin(fract(centered_uv * pixel_size + 0.5) * 3.14);
	float grid = grid_2d.x * grid_2d.y;
	grid = grid * 0.6 + 0.4;
	
	ALBEDO = vec3(0.0);
	SPECULAR = 0.25;
	ROUGHNESS = 0.45;
	
	vec3 face_mask = vec3(face_red, face_green, face_blue) * in_bounds;
	vec3 eyes = face_mask * eye_color;
	
	float is_eye = clamp(face_mask.r + face_mask.g + face_mask.b, 0.0, 1.0);
	vec3 bg = background_color * (1.0 - is_eye);
	
	EMISSION = (eyes + bg) * grid * intensity;
}