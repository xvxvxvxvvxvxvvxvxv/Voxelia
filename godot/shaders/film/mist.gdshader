shader_type spatial;
// Un velo di nebbia che scorre: tanti piani in fila, trasparenti, che si dissolvono dove toccano le cose. Va bene anche nel renderer leggero.
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform vec3 tone : source_color = vec3(0.6, 0.65, 0.8);
uniform float thickness = 0.4;
uniform float clock = 0.0;
uniform float drift = 0.25;
uniform float grain = 0.12; // quanti riccioli per metro
instance uniform float seed = 0.0;

varying vec3 v_world;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(cell), hash21(cell + vec2(1.0, 0.0)), f.x), mix(hash21(cell + vec2(0.0, 1.0)), hash21(cell + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at = vec2(v_world.x + v_world.z, v_world.y * 2.2) * grain + vec2(seed * 7.3 + clock * drift, clock * drift * 0.3 + seed);
	float cloud = noise(at) * 0.55 + noise(at * 2.3 + 5.0) * 0.3 + noise(at * 5.1 + 9.0) * 0.15;
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, OUTPUT_IS_SRGB ? depth * 2.0 - 1.0 : depth);
	vec4 behind = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	float gap = -behind.z / behind.w + VERTEX.z; // quanto manca a quello che c'è dietro
	float soft = smoothstep(0.0, 1.6, gap) * smoothstep(0.6, 4.0, -VERTEX.z);
	float edge = smoothstep(0.0, 0.25, UV.x) * smoothstep(1.0, 0.75, UV.x) * smoothstep(0.0, 0.5, UV.y);
	ALBEDO = tone;
	ALPHA = clamp(smoothstep(0.25, 0.8, cloud) * thickness * soft * edge, 0.0, 1.0);
}
