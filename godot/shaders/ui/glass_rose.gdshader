shader_type canvas_item;
// Il rosone dello zaino: un anello di 8 petali e uno di 16, cioè i 24 posti. Al centro la raggiera dietro l'eroe.
#include "glass.gdshaderinc"

const int CELLS = 24;
uniform vec4 cells[CELLS]; // colore della rarità; alfa 0 = posto vuoto
uniform int chosen = -1;
uniform int focused = -1;
uniform float side = 980.0; // pixel
uniform float rise : hint_range(0.0, 1.0) = 1.0; // l'accensione all'apertura

vec3 petal(vec2 p, float around, float r, float count, float inner, float outer, int first, out float d_out) {
	float turn = around / TAU_ * count + 0.5;
	int index = int(mod(floor(turn), count));
	int cell = first + index;
	float along = (fract(turn) - 0.5) * TAU_ / count;
	float x = sin(along) * r;
	float y = cos(along) * r;
	float slope = tan(TAU_ * 0.5 / count);
	// Un petalo: due lati dritti che si allargano, la punta tonda.
	float tip = outer / (1.0 + sin(TAU_ * 0.5 / count));
	float reach = tip * sin(TAU_ * 0.5 / count);
	float d = (y * slope - abs(x)) * cos(atan(slope));
	if (y > tip) {
		d = reach - length(vec2(x, y - tip));
	}
	d = min(d, y - inner) * side * 0.5;
	d_out = d;
	vec2 q = p * side * 0.5;
	vec2 fall = vec2(dFdx(d), dFdy(d));
	bool lit = cell == chosen;
	bool eyed = cell == focused;
	float lead = eyed ? 9.0 : 6.0;
	if (d < 0.0) {
		// I ritagli fra una punta e l'altra: vetrini blu e rubino.
		float pane = float(cell) + 50.0;
		vec3 small = mix(vec3(0.05, 0.10, 0.34), vec3(0.34, 0.03, 0.07), step(0.5, hash21(vec2(floor(turn + 0.5), count))));
		float bead = length(vec2(abs(along) - TAU_ * 0.5 / count, 0.0)) * r;
		float hole = length(vec2(bead, r - outer * 0.985)) * side * 0.5;
		vec3 color = small * blown(q, pane) * 1.5;
		if (hole < 13.0) color = vec3(1.0, 0.72, 0.25) * blown(q, 7.0) * (1.15 - hole * 0.02);
		if (abs(hole - 14.5) < 2.0) color = vec3(0.04, 0.04, 0.055);
		return color;
	}
	if (d < lead) {
		vec3 metal = leaded(d, lead, fall);
		return eyed ? mix(vec3(1.0, 0.80, 0.36), metal * 2.0, 0.25) : metal;
	}
	vec4 own = cells[cell];
	bool full = own.a > 0.5;
	vec3 tone = full ? own.rgb : vec3(0.13, 0.17, 0.42);
	float band = 21.0;
	float inside = d - lead;
	float strip = floor((y * side * 0.5) / 30.0) + (abs(x) * side * 0.5 > 24.0 ? 40.0 * sign(x) : 0.0);
	if (inside < band) {
		// La cornice colorata, a tasselli.
		float joint = min(fract((y * side * 0.5) / 30.0), 1.0 - fract((y * side * 0.5) / 30.0)) * 30.0;
		float glow = blown(q, float(cell) * 3.0 + strip) * (0.8 + 0.4 * hash21(vec2(strip, float(cell))));
		vec3 color = tone * glow * (full ? 1.25 : 0.55) * (lit ? 1.5 : 1.0);
		color = mix(vec3(0.03, 0.03, 0.045), color, smoothstep(0.6, 2.0, joint));
		return mix(vec3(0.03, 0.03, 0.045), color, smoothstep(band, band - 1.6, inside));
	}
	// Il campo: vetro scuro della stessa tinta, così l'oggetto stacca.
	float halo = 1.0 - smoothstep(0.0, 0.22, length(vec2(x, y - (inner + tip + reach) * 0.52)));
	vec3 field = mix(vec3(0.035, 0.045, 0.12), tone * 0.42, full ? 0.55 : 0.12);
	field *= blown(q, float(cell) + 11.0) * 1.05;
	field += tone * halo * (lit ? 0.55 : full ? 0.16 : 0.02);
	return field * smoothstep(0.0, 2.0, inside - band + 0.6);
}

vec4 rose(vec2 uv, float now) {
	vec2 p = (uv - 0.5) * 2.0;
	float r = length(p);
	float around = atan(p.x, -p.y);
	vec2 q = p * side * 0.5;
	vec3 color = vec3(0.0);
	float d = 0.0;
	float alpha = 1.0;
	if (r < 0.335) {
		// Raggiera d'oro e ambra intorno all'eroe.
		float ray = around / TAU_ * 24.0;
		float index = floor(ray);
		float half_width = (0.5 - abs(fract(ray) - 0.5)) * TAU_ / 24.0 * r * side * 0.5;
		vec3 gold = mod(index, 2.0) < 1.0 ? vec3(0.95, 0.62, 0.18) : vec3(0.62, 0.20, 0.10);
		float core = smoothstep(0.34, 0.05, r);
		color = gold * blown(q, index) * (0.42 + 0.75 * core);
		color = mix(vec3(0.05, 0.04, 0.05), color, smoothstep(0.8, 2.4, half_width));
		float circle = abs(r - 0.235) * side * 0.5;
		color = mix(vec3(0.05, 0.04, 0.05), color, smoothstep(1.4, 3.0, circle));
	} else if (r < 0.36) {
		color = leaded((r - 0.335) * side * 0.5, 0.025 * side * 0.5, p);
	} else if (r < 0.645) {
		color = petal(p, around, r, 8.0, 0.36, 0.64, 0, d);
	} else if (r < 0.945) {
		color = petal(p, around, r, 16.0, 0.65, 0.94, 8, d);
	} else {
		// Il cerchio di pietra e perle che regge tutto.
		float ring = (r - 0.945) * side * 0.5;
		float bead = around / TAU_ * 96.0;
		float dot_ = length(vec2((fract(bead) - 0.5) * TAU_ / 96.0 * r * side * 0.5, ring - 13.0));
		color = mix(vec3(0.05, 0.05, 0.07), vec3(0.16, 0.15, 0.2), smoothstep(26.0, 2.0, abs(ring - 13.0)));
		vec3 pearl = mod(floor(bead), 4.0) < 1.0 ? vec3(0.95, 0.28, 0.22) : vec3(0.95, 0.80, 0.50);
		color = mix(color, pearl * (1.1 - dot_ * 0.09), smoothstep(6.2, 5.0, dot_));
		alpha = smoothstep(0.999, 0.994, r);
	}
	// Il sole passa dall'alto a sinistra e una nuvola ogni tanto lo vela.
	float sun = 0.86 + 0.30 * dot(p, vec2(-0.45, -0.72)) + 0.10 * (noise2(p * 1.6 + now * 0.07) - 0.5);
	color *= sun * mix(0.12, 1.0, smoothstep(r - 0.12, r + 0.12, rise * 1.2));
	return vec4(color, alpha);
}

void fragment() {
	vec2 step_x = dFdx(UV);
	vec2 step_y = dFdy(UV);
	vec4 sum = vec4(0.0);
	for (int i = 0; i < 4; i++) {
		vec4 tap = rose(UV + step_x * TAPS[i].x + step_y * TAPS[i].y, TIME);
		sum += vec4(tap.rgb * tap.a, tap.a);
	}
	COLOR = vec4(sum.rgb / max(sum.a, 0.0001), sum.a * 0.25 * COLOR.a);
}
