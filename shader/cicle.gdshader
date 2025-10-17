shader_type sky;

// Uniforms
uniform float sun_size : hint_range(0.0002, 0.03) = 0.012;
uniform float moon_size : hint_range(0.0002, 0.02) = 0.006;
uniform vec4 sun_color : source_color = vec4(1.0, 0.92, 0.8, 1.0);
uniform vec4 day_color : source_color = vec4(0.18, 0.38, 0.95, 1.0);
uniform vec4 night_color : source_color = vec4(0.02, 0.03, 0.12, 1.0);
uniform vec4 sunset_color : source_color = vec4(1.0, 0.4, 0.1, 1.0);
uniform vec3 light_direction;
uniform float dias_transcurridos;

// Textura y parámetros de nubes
uniform sampler2D cloud_texture : hint_default_white;
uniform vec4 cloud_color : source_color = vec4(1.0);
uniform float cloud_opacity : hint_range(0.0, 1.0) = 0.5;
uniform float cloud_scale : hint_range(0.1, 10.0) = 1.0;

// Parámetros lunares
uniform vec4 moon_color1 : source_color = vec4(0.5, 0.55, 0.6, 0.3);
uniform vec4 moon_color2 : source_color = vec4(0.8, 0.6, 0.4, 0.4);
uniform vec4 moon_color3 : source_color = vec4(0.4, 0.7, 0.9, 0.35);
uniform vec4 moon_color4 : source_color = vec4(0.9, 0.4, 0.3, 0.5);
uniform vec4 moon_color5 : source_color = vec4(0.3, 0.8, 0.5, 0.3);
uniform sampler2D moon_texture : hint_default_white;
uniform float moon_texture_scale : hint_range(0.1, 10.0) = 1.0;

#define PI 3.1415926538

float generar_estrellas(vec2 uv) {
    vec2 semilla = floor(uv * 800.0);
    return step(0.999, fract(sin(dot(semilla, vec2(127.1, 311.7))) * 43758.5453));
}

vec4 obtener_color_lunar(float dias) {
    float fase = mod(dias, 30.0) / 6.0;
    int indice = int(floor(fase));
    
    if (indice == 0) return moon_color1;
    else if (indice == 1) return moon_color2;
    else if (indice == 2) return moon_color3;
    else if (indice == 3) return moon_color4;
    else return moon_color5;
}

void sky() {
    vec3 view_dir = EYEDIR;
    float sun_elevation = light_direction.y;
    
    // Coordenadas UV para proyección esférica
    vec2 uv_estrellas = vec2(atan(view_dir.x, view_dir.z)/(2.0*PI), asin(view_dir.y)/PI);
    
    // Estrellas
    float estrellas = generar_estrellas(uv_estrellas) * smoothstep(0.2, -0.2, sun_elevation);
    
    // Base del cielo
    float transicion = smoothstep(-0.5, 0.5, sun_elevation);
    vec4 base_atmosphere = mix(night_color, day_color, transicion);
    
    // Transición cromática
    float sunset_intensity = 1.0 - smoothstep(0.0, 0.3, abs(sun_elevation));
    vec4 atmosphere_color = mix(base_atmosphere, sunset_color, sunset_intensity * 0.8);
    
    // Gradiente vertical
    float vertical = smoothstep(0.0, 0.6, abs(view_dir.y));
    vec3 sky_color = mix(atmosphere_color.rgb * 1.6, atmosphere_color.rgb * 0.8, vertical);
    
    // Aplicar nubes
    vec2 uv_nubes = uv_estrellas * cloud_scale;
    vec4 muestra_nube = texture(cloud_texture, uv_nubes);
    float alpha_nube = muestra_nube.a * cloud_opacity;
    sky_color = mix(sky_color, muestra_nube.rgb * cloud_color.rgb, alpha_nube);
    
    // Sol
    float sun_angle = dot(view_dir, light_direction);
    float sun_intensidad = smoothstep(1.0 - sun_size, 1.0, sun_angle);
    sky_color = mix(sky_color, sun_color.rgb * 2.5, sun_intensidad);
    
    // Luna
    vec4 current_moon_color = obtener_color_lunar(dias_transcurridos);
    vec3 moon_dir = -normalize(light_direction);
    
    if (dot(view_dir, moon_dir) > 1.0 - moon_size) {
        vec3 tangent = normalize(cross(moon_dir, vec3(0.0, 1.0, 0.0)));
        vec3 bitangent = normalize(cross(moon_dir, tangent));
        vec2 moon_uv = vec2(dot(view_dir, tangent), dot(view_dir, bitangent)) * moon_texture_scale + 0.5;
        vec4 moon_tex = texture(moon_texture, moon_uv);
        
        sky_color = mix(
            sky_color,
            current_moon_color.rgb * moon_tex.rgb * 1.5,
            moon_tex.a * current_moon_color.a
        );
    }
    
    COLOR = min(sky_color + estrellas * 0.7, vec3(1.0));
}