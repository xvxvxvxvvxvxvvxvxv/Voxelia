shader_type canvas_item;
// La vita in dodici vetri di rubino intorno al livello; fuori, la fatica in un filo di vetrini d'ambra.
#include "glass.gdshaderinc"

uniform float side = 210.0;
uniform float life : hint_range(0.0, 1.0) = 0.7;
uniform float stamina : hint_range(0.0, 1.0) = 0.8;

vec4 dial(vec2 uv, float now) {
	vec2 p = (uv - 0.5) * 2.0;
	float r = length(p);
	float turn = fract(atan(p.x, -p.y) / TAU_ + 1.0);
	vec2 q = p * side * 0.5;
	vec3 color = vec3(0.03, 0.03, 0.045);
	if (r < 0.40) {
		color = vec3(0.05, 0.09, 0.30) * blown(q, 3.0) * (1.25 - r * 1.2);
	} else if (r > 0.43 && r < 0.80) {
		float count = 12.0;
		float pane = floor(turn * count);
		float edge = (0.5 - abs(fract(turn * count) - 0.5)) / count * TAU_ * r * side * 0.5;
		float inside = min(edge, min(r - 0.43, 0.80 - r) * side * 0.5);
		float part = clamp(life * count - pane, 0.0, 1.0);
		float on = step(fract(turn * count), part);
		vec3 ruby = mix(vec3(0.95, 0.10, 0.10), vec3(1.0, 0.30, 0.12), hash21(vec2(pane, 2.0)) * 0.6);
		vec3 glass = mix(vec3(0.10, 0.035, 0.06), ruby * 1.15, on) * blown(q, pane + 20.0);
		color = mix(color, glass, smoothstep(1.0, 2.6, inside));
	} else if (r > 0.835 && r < 0.95) {
		float count = 36.0;
		float pane = floor(turn * count);
		float edge = (0.5 - abs(fract(turn * count) - 0.5)) / count * TAU_ * r * side * 0.5;
		float inside = min(edge, min(r - 0.835, 0.95 - r) * side * 0.5);
		float on = step(pane + 0.5, stamina * count);
		vec3 glass = mix(vec3(0.09, 0.07, 0.04), vec3(1.0, 0.70, 0.16), on) * blown(q, pane + 70.0);
		color = mix(color, glass, smoothstep(0.7, 1.8, inside));
	}
	color *= 0.95 + 0.25 * dot(p, vec2(-0.5, -0.7));
	return vec4(color, smoothstep(1.0, 0.985, r));
}

void fragment() {
	vec2 step_x = dFdx(UV);
	vec2 step_y = dFdy(UV);
	vec4 sum = vec4(0.0);
	for (int i = 0; i < 4; i++) {
		vec4 tap = dial(UV + step_x * TAPS[i].x + step_y * TAPS[i].y, TIME);
		sum += vec4(tap.rgb * tap.a, tap.a);
	}
	COLOR = vec4(sum.rgb / max(sum.a, 0.0001), sum.a * 0.25 * COLOR.a);
}
