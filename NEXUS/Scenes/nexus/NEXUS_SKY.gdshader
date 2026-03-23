shader_type sky;

// --- Colores Generales ---
uniform vec4 sky_color : source_color = vec4(0.01, 0.02, 0.04, 1.0); 
uniform vec4 horizon_color : source_color = vec4(0.15, 0.07, 0.02, 1.0); 

// --- Controles de Estrellas (NUEVO) ---
uniform float stars_sharpness : hint_range(0.0, 1.0) = 0.9; // 1.0 = Puntos perfectos, 0.0 = Bolitas difusas
uniform float stars_scale : hint_range(0.1, 3.0) = 1.5; // Mayor valor = Estrellas más pequeñas y juntas
uniform float stars_density : hint_range(0.1, 5.0) = 1.0; // Multiplicador de cantidad de estrellas
uniform float stars_brightness : hint_range(0.1, 10.0) = 1.0; // Brillo global de las estrellas

// --- Colores de la Vía Láctea ---
uniform vec4 mw_core_color : source_color = vec4(0.8, 0.45, 0.2, 1.0); 
uniform vec4 mw_edge_color : source_color = vec4(0.1, 0.2, 0.4, 1.0);  
uniform vec4 mw_dust_color : source_color = vec4(0.02, 0.01, 0.01, 1.0); 

// --- Controles de la Vía Láctea ---
uniform float mw_intensity : hint_range(0.0, 5.0) = 1.5;
uniform float mw_angle : hint_range(0.0, 6.28) = 1.2; 
uniform sampler2D mw_noise_tex : repeat_enable, filter_linear_mipmap; 
uniform sampler2D dust_noise_tex : repeat_enable, filter_linear_mipmap; 

// --- Funciones Procedurales ---

float hash3(vec3 p) {
    p = fract(p * vec3(443.897, 441.423, 437.195));
    p += dot(p, p.yxz + 19.19);
    return fract((p.x + p.y) * p.z);
}

// Generador de estrellas con variables conectadas al inspector
vec3 generate_stars(vec3 dir, float base_scale, float base_density, float base_brightness) {
    // Aplicamos el multiplicador de escala global
    vec3 p = dir * base_scale * stars_scale;
    vec3 i = floor(p);
    vec3 f = fract(p);
    
    float h = hash3(i); 
    
    vec3 offset = vec3(hash3(i + 12.0), hash3(i + 34.0), hash3(i + 56.0));
    float dist = length(f - offset);
    
    // Aplicamos el multiplicador de densidad
    float current_density = base_density * stars_density;
    float star_intensity = smoothstep(1.0 - current_density, 1.0, h);
    
    // Control de Nitidez desde el inspector:
    // Si sharpness es 0.0, el borde exterior es 0.3 (difuso)
    // Si sharpness es 1.0, el borde exterior es 0.01 (súper nítido)
    float outer_edge = mix(0.3, 0.01, stars_sharpness); 
    float star_shape = smoothstep(outer_edge, 0.002, dist); 
    
    float color_hash = hash3(i + 100.0);
    vec3 star_color = mix(vec3(0.7, 0.8, 1.0), vec3(1.0, 0.8, 0.6), color_hash);
    
    // Aplicamos el multiplicador de brillo
    return star_color * star_shape * star_intensity * base_brightness * stars_brightness;
}

vec3 rotate(vec3 v, vec3 axis, float angle) {
    float s = sin(angle);
    float c = cos(angle);
    float oc = 1.0 - c;
    return (v * (vec3(oc * axis.x * axis.x + c, oc * axis.x * axis.y - axis.z * s, oc * axis.z * axis.x + axis.y * s) +
             oc * axis.y * axis.y + c + oc * axis.y * axis.z - axis.x * s + oc * axis.z * axis.z + c + oc * axis.x * axis.z + axis.y * s));
}

vec2 dir_to_uv(vec3 dir) {
    return vec2(0.5 + 0.5 * atan(dir.x, -dir.z) / 3.14159, acos(dir.y) / 3.14159);
}

// --- Shader Principal ---

void sky() {
    vec3 view = normalize(EYEDIR);
    vec3 final_color = sky_color.rgb;

    // 1. Capas de Estrellas Procedurales (Se escalan automáticamente con los uniforms)
    final_color += generate_stars(view, 400.0, 0.05, 1.5);  
    final_color += generate_stars(view, 250.0, 0.02, 2.5);  
    final_color += generate_stars(view, 100.0, 0.005, 5.0); 

    // 2. Vía Láctea
    vec3 mw_axis = normalize(vec3(0.2, 1.0, 0.3));
    vec3 mw_view = rotate(view, mw_axis, mw_angle);
    vec2 mw_uv = dir_to_uv(mw_view);
    
    vec2 detail_uv = mw_uv * 2.0;

    float mw_noise = texture(mw_noise_tex, detail_uv).r;
    float dust_noise = texture(dust_noise_tex, detail_uv * 1.5).r;

    float band = smoothstep(0.4, 0.0, abs(mw_view.y)); 
    float warped_band = clamp(band * mw_noise * 2.0, 0.0, 1.0);
    
    float dust_mask = smoothstep(0.3, 0.7, dust_noise) * band;
    float nebulosity = warped_band * (1.0 - dust_mask * 0.9);

    vec3 current_mw_color = mix(mw_edge_color.rgb, mw_core_color.rgb, smoothstep(0.2, 0.8, nebulosity));
    current_mw_color = mix(current_mw_color, mw_dust_color.rgb, dust_mask);

    final_color += current_mw_color * nebulosity * mw_intensity;

    // 3. Horizonte
    float horizon_gradient = smoothstep(0.2, -0.2, view.y);
    final_color = mix(final_color, horizon_color.rgb, horizon_gradient * 0.8);

    COLOR = final_color;
}