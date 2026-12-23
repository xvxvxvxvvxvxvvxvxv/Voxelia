shader_type spatial;
// L'Arazzo: ogni voxel è un punto di lana. Pochi colori tinti con le erbe, luce a tre gradini presa al centro del voxel,
// e da vicino l'intreccio del filo.
render_mode cull_back, specular_disabled, ambient_light_disabled;

#include "voxel.gdshaderinc"

const int DYES = 18;
uniform vec3 dyes[DYES]; // sRGB, come i colori dei voxel
uniform vec3 cut_color = vec3(0.49, 0.18, 0.16);
uniform vec3 shade_dye = vec3(0.17, 0.21, 0.33);
uniform float shade_depth : hint_range(0.0, 1.0) = 0.5;
uniform float wind = 0.5;
uniform float glow = 0.5;
uniform float dye_strength : hint_range(0.0, 1.0) = 0.85;
varying vec3 v_world;

void vertex() {
	v_material = int(CUSTOM0.r * 255.0 + 0.5);
	v_edges = int(CUSTOM0.g * 255.0 + 0.5);
	v_glow = CUSTOM0.b;
	v_cell = VERTEX * 20.0;
	v_normal = NORMAL;
	v_seed = floor(MODEL_MATRIX[3].xyz * 3.7);
	vec3 u;
	vec3 v;
	face_axes(NORMAL, u, v);
	v_side_u = MODELVIEW_NORMAL_MATRIX * u;
	v_side_v = MODELVIEW_NORMAL_MATRIX * v;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (CUSTOM0.a > 0.0) {
		VERTEX += (inverse(MODEL_MATRIX) * vec4(wind_offset(v_world, CUSTOM0.a, wind, TIME), 0.0)).xyz;
	}
}

// Due tinte sono vicine se hanno lo stesso tono: la differenza di chiaro e scuro conta meno.
float unlike(vec3 a, vec3 b) {
	const vec3 LUMA = vec3(0.3, 0.59, 0.11);
	float light = dot(a - b, LUMA);
	vec3 hue = (a - b) - light;
	return light * light + 2.6 * dot(hue, hue);
}

// La tinta più vicina e la seconda. Le mezze tinte si fanno a tratteggio, come al telaio: file di fili alternate.
vec3 dyed(vec3 color, float hatch) {
	float best = 9.0;
	float second = 9.0;
	vec3 a = color;
	vec3 b = color;
	for (int i = 0; i < DYES; i++) {
		float d = unlike(color, dyes[i]);
		if (d < best) {
			second = best;
			b = a;
			best = d;
			a = dyes[i];
		} else if (d < second) {
			second = d;
			b = dyes[i];
		}
	}
	float share = sqrt(best) / max(0.0001, sqrt(best) + sqrt(second));
	return share > 0.30 && hatch < (share - 0.22) * 1.7 ? b : a;
}

void fragment() {
	vec2 place = UV;
	vec2 pixel = fwidth(place);
	float near = 1.0 - smoothstep(0.16, 0.5, max(pixel.x, pixel.y));
	vec3 cell = floor(v_cell - v_normal * 0.5 + 0.001);
	float dice = hash31(cell + v_seed);
	vec3 raw = v_material == 19 ? cut_color : COLOR.rgb;
	// I tratti: lunghi cinque o sei punti, solo sulle file pari finché la mezza tinta è chiara.
	vec2 loom = floor(place + 0.001) + v_seed.xz;
	float row = loom.y;
	float stretch = floor((loom.x + hash31(vec3(row, 3.0, v_seed.y)) * 9.0) / 6.0);
	float hatch = hash31(vec3(stretch, row, v_normal.y + 5.0)) * 0.5 + (mod(row, 2.0) < 0.5 ? 0.0 : 0.5);
	vec3 color = mix(raw, dyed(raw, hatch), v_material == 19 ? 0.0 : dye_strength);
	// L'occlusione diventa un filo più scuro negli angoli, non una sfumatura.
	color = mix(color, shade_dye, (1.0 - step(0.42, COLOR.a + (dice - 0.5) * 0.3)) * 0.42);
	// Il punto: due fili in diagonale che si toccano, con il solco in mezzo.
	vec2 f = fract(place);
	float lean = f.y + (f.x < 0.5 ? f.x : 1.0 - f.x) * 0.9;
	float strand = 0.5 + 0.5 * cos(lean * 6.2831);
	float groove = smoothstep(0.0, 0.16, min(f.x, 1.0 - f.x)) * smoothstep(0.0, 0.14, abs(f.x - 0.5));
	color *= mix(1.0, (0.80 + 0.26 * strand) * mix(0.78, 1.04, groove), near);
	color *= 0.97 + 0.06 * hash31(cell + 11.0);
	ALBEDO = to_linear(color, OUTPUT_IS_SRGB);
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * v_glow * glow;
	// La luce si prende al centro del voxel: l'ombra ha il bordo a gradini, come il disegno.
	vec3 world_cell = (floor(v_world * 20.0 - (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz * 0.5) + 0.5) / 20.0;
	LIGHT_VERTEX = (VIEW_MATRIX * vec4(world_cell + (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz * 0.03, 1.0)).xyz;
}

void light() {
	float lit = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	if (LIGHT_IS_DIRECTIONAL) {
		float level = lit > 0.62 ? 1.0 : lit > 0.3 ? 0.84 : 0.0;
		DIFFUSE_LIGHT += mix(to_linear(vec3(0.62, 0.66, 0.80), OUTPUT_IS_SRGB) * (1.0 - shade_depth * 0.5), vec3(1.0), level) * LIGHT_COLOR / PI;
	} else if (v_material != 19) { // la cima tagliata delle rocce è fuori dal mondo: i fuochi non la toccano
		float level = floor(clamp(ATTENUATION * (0.35 + 0.65 * clamp(dot(NORMAL, LIGHT), 0.0, 1.0)), 0.0, 1.0) * 4.0 + 0.35) / 4.0;
		DIFFUSE_LIGHT += level * LIGHT_COLOR / PI;
	}
}
