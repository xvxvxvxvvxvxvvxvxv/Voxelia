shader_type canvas_item;
// Una finestra di vetro piombato, a punta o dritta: cornice colorata e campo scuro per leggerci sopra.
#include "glass.gdshaderinc"

uniform vec2 measure = vec2(200.0, 300.0); // pixel
uniform float arch = 90.0; // altezza della punta, 0 = rettangolo
uniform vec3 tone = vec3(0.2, 0.4, 0.9);
uniform vec3 field = vec3(0.03, 0.035, 0.08);
uniform float band = 16.0;
uniform float field_alpha : hint_range(0.0, 1.0) = 0.92;
uniform float lit : hint_range(0.0, 2.0) = 1.0;
uniform float focus : hint_range(0.0, 1.0) = 0.0;
uniform float fill : hint_range(0.0, 1.0) = 1.0; // quanta parte è accesa, dal basso: serve alle ricariche
uniform float pane = 1.0;

vec4 window(vec2 uv, float now) {
	vec2 q = uv * measure;
	vec2 half_size = measure * 0.5;
	float x = q.x - half_size.x;
	float d = min(half_size.x - abs(x), measure.y - q.y);
	if (arch > 0.5) {
		float c = (arch * arch - half_size.x * half_size.x) / (2.0 * half_size.x);
		float radius = c + half_size.x;
		if (q.y < arch) {
			vec2 up = vec2(abs(x) + c, arch - q.y);
			d = radius - length(up);
		}
	} else {
		d = min(d, q.y);
	}
	vec2 fall = vec2(dFdx(d), dFdy(d));
	float lead = mix(5.0, 8.0, focus);
	vec3 color;
	float alpha = 1.0;
	if (d < lead) {
		color = leaded(d, lead, fall);
		color = mix(color, vec3(1.0, 0.80, 0.36), focus * 0.85);
	} else if (d < lead + band) {
		float run = abs(x) > half_size.x - lead - band - 1.0 && q.y > arch ? q.y : (q.y <= arch ? q.x * 0.8 + q.y * 0.6 : q.x);
		float step_ = 34.0;
		float index = floor(run / step_) + (x > 0.0 ? 31.0 : 0.0);
		float joint = min(fract(run / step_), 1.0 - fract(run / step_)) * step_;
		color = tone * blown(q, index + pane * 13.0) * (0.75 + 0.5 * hash21(vec2(index, pane))) * lit * 1.2;
		color = mix(vec3(0.03, 0.03, 0.045), color, smoothstep(0.6, 2.0, joint));
		color = mix(color, vec3(0.03, 0.03, 0.045), smoothstep(lead + band - 1.8, lead + band - 0.4, d));
	} else {
		float height = 1.0 - q.y / measure.y;
		float on = smoothstep(fill + 0.01, fill - 0.01, height);
		color = field * blown(q, pane + 5.0) * mix(0.35, 1.0, on);
		alpha = field_alpha;
	}
	return vec4(color, alpha * smoothstep(0.0, 1.2, d));
}

void fragment() {
	vec2 step_x = dFdx(UV);
	vec2 step_y = dFdy(UV);
	vec4 sum = vec4(0.0);
	for (int i = 0; i < 4; i++) {
		vec4 tap = window(UV + step_x * TAPS[i].x + step_y * TAPS[i].y, TIME);
		sum += vec4(tap.rgb * tap.a, tap.a);
	}
	COLOR = vec4(sum.rgb / max(sum.a, 0.0001), sum.a * 0.25 * COLOR.a);
}
