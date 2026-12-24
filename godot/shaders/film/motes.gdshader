shader_type spatial;
// Cubetti sospesi nell'aria: polvere nella luce, braci, pioggia, neve, l'ombra viola di Malakar. Stanno in una scatola che si ripete,
// e il loro posto dipende solo dall'orologio del filmato.
render_mode unshaded, shadows_disabled, ambient_light_disabled, fog_disabled;

uniform vec3 box = vec3(10.0, 5.0, 10.0);
uniform vec3 flow = vec3(0.0, 0.2, 0.0); // metri al secondo
uniform float sway = 0.3; // quanto ondeggiano, in metri
uniform float clock = 0.0;
uniform vec3 shape = vec3(0.03);
uniform vec3 tone_a : source_color = vec3(1.0);
uniform vec3 tone_b : source_color = vec3(1.0);
uniform float force = 1.0; // sopra 1 brillano
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float spin = 1.0;

varying vec3 v_tone;

void vertex() {
	vec4 luck = INSTANCE_CUSTOM;
	vec3 drift = flow * clock * (0.7 + 0.6 * luck.w);
	vec3 place = fract(luck.xyz + drift / box);
	vec3 from_edge = min(place, 1.0 - place);
	// Nascono e spariscono ai bordi della scatola, senza saltare.
	float shown = smoothstep(0.0, 0.12, min(from_edge.y, min(from_edge.x, from_edge.z))) * step(luck.w, amount);
	vec3 at = (place - 0.5) * box;
	at.x += sin(clock * (0.6 + luck.x) + luck.y * 40.0) * sway;
	at.z += cos(clock * (0.5 + luck.z) + luck.x * 40.0) * sway;
	float turn = (clock * (0.5 + luck.y * 2.0) + luck.z * 6.28) * spin;
	vec3 corner = VERTEX * shape * (0.5 + luck.y) * shown;
	corner.xz = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * corner.xz;
	corner.xy = mat2(vec2(cos(turn * 0.7), sin(turn * 0.7)), vec2(-sin(turn * 0.7), cos(turn * 0.7))) * corner.xy;
	VERTEX = corner + at;
	v_tone = mix(tone_a, tone_b, luck.z);
}

void fragment() {
	ALBEDO = v_tone * force;
}
