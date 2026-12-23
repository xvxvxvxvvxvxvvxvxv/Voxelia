shader_type canvas_item;
// La bussola: un piccolo rosone di otto petali. Si accendono quelli verso la meta; il nord ha un vetro bianco.
#include "glass.gdshaderinc"

uniform float side = 170.0;
uniform float north = 0.0; // radianti, in senso orario da «in alto»
uniform float goal = 1.0;

float apart(float a, float b) {
	return abs(mod(a - b + TAU_ * 1.5, TAU_) - TAU_ * 0.5);
}

vec4 compass(vec2 uv, float now) {
	vec2 p = (uv - 0.5) * 2.0;
	float r = length(p);
	float around = atan(p.x, -p.y);
	vec2 q = p * side * 0.5;
	vec3 color = vec3(0.03, 0.03, 0.045);
	float turn = (around - north) / TAU_ * 8.0 + 0.5;
	float pane = mod(floor(turn), 8.0);
	float along = (fract(turn) - 0.5) * TAU_ / 8.0;
	float middle = (floor(turn)) / 8.0 * TAU_ + north;
	if (r < 0.24) {
		color = vec3(1.0, 0.76, 0.30) * blown(q, 1.0) * 1.1 * smoothstep(0.24, 0.20, r);
	} else if (r < 0.94) {
		float x = sin(along) * r;
		float y = cos(along) * r;
		float width = tan(TAU_ / 16.0);
		float tip = 0.93 / (1.0 + sin(TAU_ / 16.0));
		float d = (y * width - abs(x)) * 0.92;
		if (y > tip) d = tip * sin(TAU_ / 16.0) - length(vec2(x, y - tip));
		d = min(d, y - 0.27) * side * 0.5;
		float on = smoothstep(0.62, 0.12, apart(middle, goal));
		bool is_north = pane < 0.5;
		vec3 cold = is_north ? vec3(0.75, 0.80, 0.95) : mix(vec3(0.05, 0.12, 0.42), vec3(0.10, 0.22, 0.55), mod(pane, 2.0));
		vec3 glass = mix(cold, vec3(1.0, 0.66, 0.14) * 1.35, on) * blown(q, pane + 9.0);
		color = d > 0.0 ? mix(color, glass, smoothstep(1.4, 3.2, d)) : vec3(0.26, 0.03, 0.06) * blown(q, pane + 30.0);
	}
	color *= 0.95 + 0.25 * dot(p, vec2(-0.5, -0.7));
	return vec4(color, smoothstep(1.0, 0.98, r));
}

void fragment() {
	vec2 step_x = dFdx(UV);
	vec2 step_y = dFdy(UV);
	vec4 sum = vec4(0.0);
	for (int i = 0; i < 4; i++) {
		vec4 tap = compass(UV + step_x * TAPS[i].x + step_y * TAPS[i].y, TIME);
		sum += vec4(tap.rgb * tap.a, tap.a);
	}
	COLOR = vec4(sum.rgb / max(sum.a, 0.0001), sum.a * 0.25 * COLOR.a);
}
