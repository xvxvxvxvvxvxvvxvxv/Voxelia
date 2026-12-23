shader_type spatial;
// L'acqua dell'Arazzo: onde tessute, file di filo blu e bianco che scorrono. Niente trasparenze: la lana non ne ha.
render_mode cull_back, specular_disabled, ambient_light_disabled;

#include "voxel.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.1, 0.2, 0.3);
uniform vec3 foam : source_color = vec3(0.9, 0.85, 0.7);
uniform float clarity = 0.1;
uniform float flow = 0.4;
varying vec3 v_world;

void vertex() {
	v_material = int(CUSTOM0.r * 255.0 + 0.5);
	v_edges = int(CUSTOM0.g * 255.0 + 0.5);
	v_glow = CUSTOM0.b;
	v_cell = VERTEX * 20.0;
	v_normal = NORMAL;
	v_seed = vec3(0.0);
	v_side_u = vec3(0.0);
	v_side_v = vec3(0.0);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	bool water = v_material == 18;
	vec3 up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec2 cell = floor(v_world.xz * 20.0 + 0.001);
	vec3 color = to_linear(COLOR.rgb, OUTPUT_IS_SRGB);
	if (water && up.y > 0.5) {
		// Onde a dorso di mulo, come nei mari degli arazzi: ogni fila è spostata di mezza onda.
		float row = floor(cell.y / 7.0);
		float shift = mod(row, 2.0) * 9.0 + floor(TIME * flow * 4.0) * (mod(row, 2.0) * 2.0 - 1.0);
		float x = mod(cell.x + shift, 18.0) - 9.0;
		float y = mod(cell.y, 7.0);
		float crest = floor(5.4 - x * x * 0.075);
		color = y == crest ? foam : (y > crest ? deep : mix(deep, vec3(0.16, 0.33, 0.45), 0.75));
		vec4 side = vec4(UV.x, UV2.x - UV.x, UV.y, UV2.y - UV.y);
		vec4 wall = vec4(edge_bit(v_edges, 0, 2), edge_bit(v_edges, 1, 2), edge_bit(v_edges, 2, 2), edge_bit(v_edges, 3, 2));
		vec4 shore = step(side, vec4(1.0)) * wall;
		color = mix(color, foam, max(max(shore.x, shore.y), max(shore.z, shore.w)));
	} else if (water) {
		color = mix(vec3(0.16, 0.33, 0.45), foam, step(0.5, hash31(floor(v_world * 20.0) + floor(TIME * 5.0))));
	}
	vec2 f = fract(UV);
	vec2 pixel = fwidth(UV);
	float near = 1.0 - smoothstep(0.16, 0.5, max(pixel.x, pixel.y));
	color *= mix(1.0, 0.86 + 0.2 * cos((f.y + (f.x < 0.5 ? f.x : 1.0 - f.x) * 0.9) * 6.2831), near);
	ALBEDO = color;
	ROUGHNESS = 1.0;
	EMISSION = color * v_glow;
}

void light() {
	float lit = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += (lit > 0.3 ? vec3(1.0) : vec3(0.45, 0.5, 0.66)) * LIGHT_COLOR / PI;
	}
}
