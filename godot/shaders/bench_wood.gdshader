shader_type spatial;
// Il legno del banco da lavoro: assi larghe, venature lunghe, qualche nodo. Tutto calcolato, nessuna immagine.
uniform vec3 light_tone : source_color = vec3(0.36, 0.23, 0.14);
uniform vec3 dark_tone : source_color = vec3(0.22, 0.13, 0.08);
uniform float plank = 9.0;
uniform float grain = 1.0;

varying vec3 v_world;

float hash21(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1130));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 17.0);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec2 p = n.y > 0.5 ? v_world.xz : (n.x > 0.5 ? v_world.zy : v_world.xy);
	float board = floor(p.y / plank);
	float edge = abs(fract(p.y / plank) - 0.5) * 2.0;
	vec2 q = vec2(p.x * 0.05 + board * 7.3, p.y * 0.55);
	float bend = value_noise(q * 0.8) * 4.0;
	float rings = sin((q.y * 3.0 + bend) * 6.2831);
	float fine = value_noise(vec2(p.x * 0.7, p.y * 22.0));
	float tone = 0.5 + 0.28 * rings * grain + 0.35 * (fine - 0.5) + 0.3 * (hash21(vec2(board, 3.0)) - 0.5);
	ALBEDO = mix(dark_tone, light_tone, clamp(tone, 0.0, 1.0)) * mix(0.35, 1.0, smoothstep(1.0, 0.985, edge));
	ROUGHNESS = 0.55 + 0.25 * fine;
	SPECULAR = 0.4;
}
