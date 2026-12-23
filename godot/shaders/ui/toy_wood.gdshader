shader_type spatial;
// Il legno dei pezzi della Bottega: anelli veri nel volume, così le venature girano l'angolo come in un blocco tagliato.
uniform vec3 light_tone : source_color = vec3(0.85, 0.72, 0.54);
uniform vec3 dark_tone : source_color = vec3(0.70, 0.53, 0.34);
uniform vec3 along = vec3(1.0, 0.0, 0.0);
uniform float rings = 5.0;
uniform float paint : hint_range(0.0, 1.0) = 0.0; // 1 = verniciato: le venature si intuiscono appena
uniform float gloss = 0.5;

varying vec3 v_point;
varying flat vec3 v_offset;

float hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1130, 0.13787));
	p += dot(p, p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash31(i), hash31(i + vec3(1.0, 0.0, 0.0)), f.x), mix(hash31(i + vec3(0.0, 1.0, 0.0)), hash31(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(hash31(i + vec3(0.0, 0.0, 1.0)), hash31(i + vec3(1.0, 0.0, 1.0)), f.x), mix(hash31(i + vec3(0.0, 1.0, 1.0)), hash31(i + vec3(1.0, 1.0, 1.0)), f.x), f.y), f.z);
}

void vertex() {
	v_point = VERTEX;
	vec3 seat = MODEL_MATRIX[3].xyz;
	v_offset = vec3(hash31(seat + 1.0), hash31(seat + 5.0), hash31(seat + 9.0)) * 40.0;
}

void fragment() {
	vec3 axis = normalize(along);
	vec3 p = v_point + v_offset;
	float run = dot(p, axis);
	vec3 across = p - axis * run;
	across += (noise3(vec3(run * 0.22, across.yz * 0.35)) - 0.5) * 1.4;
	float r = length(across) * rings * 0.35;
	float ring = pow(0.5 + 0.5 * sin(r * 6.2831), 2.0);
	float pores = noise3(vec3(run * 1.6, dot(across, vec3(1.0)) * 26.0, across.y * 26.0));
	float tone = clamp(ring * 0.62 + pores * 0.34, 0.0, 1.0);
	vec3 bare = mix(light_tone, dark_tone, tone);
	vec3 painted = light_tone * (0.93 + 0.10 * (1.0 - tone));
	ALBEDO = mix(bare, painted, paint) * (0.94 + 0.12 * hash31(v_offset));
	ROUGHNESS = mix(0.72, 0.38, gloss * mix(0.7, 1.0, paint)) + 0.12 * tone;
	SPECULAR = 0.45;
}
