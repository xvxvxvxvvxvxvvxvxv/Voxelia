shader_type spatial;
// Una lama di luce che entra da una finestra: si somma a quello che ha dietro e ai bordi non c'è.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;

uniform vec3 tone : source_color = vec3(1.0, 0.86, 0.6);
uniform float force = 0.12;
uniform float clock = 0.0;

void fragment() {
	float across = smoothstep(0.0, 0.3, UV.x) * smoothstep(1.0, 0.7, UV.x);
	float along = smoothstep(0.0, 0.06, UV.y) * pow(1.0 - UV.y, 1.2);
	float shimmer = 0.85 + 0.15 * sin(UV.x * 21.0 + clock * 0.35) * sin(UV.x * 9.0 - clock * 0.21);
	ALBEDO = tone * force * across * along * shimmer;
}
