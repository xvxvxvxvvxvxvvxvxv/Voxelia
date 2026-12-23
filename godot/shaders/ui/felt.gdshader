shader_type spatial;
// Panno da falegname: fibre corte in tutte le direzioni, bordi chiari contro luce.
uniform vec3 tone : source_color = vec3(0.12, 0.22, 0.16);
varying vec3 v_world;

float hash21(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1130));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 17.0);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = v_world.xz;
	float turn = noise2(p * 3.0) * 6.2831;
	vec2 lean = vec2(cos(turn), sin(turn));
	float fibre = noise2(vec2(dot(p, lean) * 9.0, dot(p, vec2(-lean.y, lean.x)) * 42.0));
	float worn = noise2(p * 0.7 + 7.0);
	ALBEDO = tone * (0.72 + 0.5 * fibre) * (0.9 + 0.2 * worn);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
	RIM = 0.35;
	RIM_TINT = 0.6;
}
