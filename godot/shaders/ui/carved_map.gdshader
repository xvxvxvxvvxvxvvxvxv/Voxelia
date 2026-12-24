shader_type canvas_item;
// Una zona intagliata nel legno e dipinta, vista dall'alto. L'immagine ha un punto per casella: il colore, e nell'alfa quanto è alta.
// Tutto il rilievo si calcola qui, così la mappa è nitida a qualunque ingrandimento e costa un rettangolo solo.
uniform sampler2D board : filter_nearest, repeat_disable, source_color; // la stessa immagine che si disegna
uniform float side = 64.0; // caselle per lato
uniform vec3 bank : source_color = vec3(0.42, 0.27, 0.19); // il legno intorno alla zona
uniform vec3 under_trees : source_color = vec3(0.62, 0.62, 0.40);

const float TREE = 0.55; // le caselle con quest'altezza sono alberelli torniti
const float TUFT = 0.45; // e queste un cespuglio o un oggetto basso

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

bool is_near(float a, float b) {
	return abs(a - b) < 0.02;
}

vec4 cell_at(vec2 cell) {
	if (cell.x < 0.0 || cell.y < 0.0 || cell.x >= side || cell.y >= side) {
		return vec4(bank, 0.75);
	}
	return texelFetch(board, ivec2(cell), 0);
}

// L'altezza che conta per ombre e spigoli: un albero poggia sul prato.
float ground(vec4 cell) {
	return is_near(cell.a, TREE) || is_near(cell.a, TUFT) ? 0.4 : cell.a;
}

void fragment() {
	vec2 p = UV * side;
	vec2 here = floor(p);
	vec2 f = p - here;
	float px = max(fwidth(p.x) + fwidth(p.y), 0.0001) * 0.5;
	vec4 cell = cell_at(here);
	float h = ground(cell);
	bool is_round = cell.a > 0.42 && cell.a < 0.6;
	vec3 tone = is_round ? under_trees : cell.rgb;
	// Il legno sotto la vernice.
	float grain = noise2(vec2(p.x * 0.7, p.y * 9.0)) * 0.6 + noise2(vec2(p.x * 2.5, p.y * 30.0)) * 0.4;
	tone *= 0.93 + 0.13 * grain;
	// Ogni casella è un tassello: la fessura si vede appena, e sparisce da lontano.
	float seam = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	tone *= 1.0 - 0.10 * (1.0 - smoothstep(0.0, 0.03 + px, seam)) * clamp(1.0 - px * 9.0, 0.0, 1.0);

	// La luce viene da in alto a sinistra: chi è più alto fa ombra in basso a destra.
	float shade = 0.0;
	for (int i = 1; i <= 6; i++) {
		float step_out = float(i) * 0.13;
		float over = ground(cell_at(floor(p - vec2(0.62, 0.78) * step_out))) - h;
		shade = max(shade, step(step_out * 0.62, over) * (1.0 - step_out * 0.45));
	}
	tone *= 1.0 - 0.42 * shade;

	// Gli spigoli: chiari dalla parte della luce, scuri dall'altra.
	float rim = 0.09 + px;
	vec4 around = vec4(ground(cell_at(here + vec2(-1.0, 0.0))), ground(cell_at(here + vec2(0.0, -1.0))), ground(cell_at(here + vec2(1.0, 0.0))), ground(cell_at(here + vec2(0.0, 1.0))));
	vec4 lower = step(vec4(0.04), vec4(h) - around);
	vec4 near = 1.0 - smoothstep(vec4(0.0), vec4(rim), vec4(f.x, f.y, 1.0 - f.x, 1.0 - f.y));
	tone *= 1.0 + 0.24 * max(near.x * lower.x, near.y * lower.y) - 0.30 * max(near.z * lower.z, near.w * lower.w);
	// La parete di fronte alla luce, vista da dentro l'incavo.
	vec4 higher = step(vec4(0.04), around - vec4(h));
	tone *= 1.0 + 0.16 * max(near.z * higher.z, near.w * higher.w);

	if (is_round) {
		bool is_tree = cell.a > 0.5;
		vec2 seat = vec2(0.5) + (vec2(hash21(here), hash21(here + 7.0)) - 0.5) * (is_tree ? 0.22 : 0.4);
		float size = (is_tree ? 0.47 : 0.21) + 0.07 * hash21(here + 3.0);
		float cast = length(f - seat - vec2(0.10, 0.13) * (is_tree ? 1.0 : 0.6));
		tone *= 1.0 - 0.38 * (1.0 - smoothstep(size - 0.05, size + 0.06 + px, cast));
		float away = length(f - seat);
		float ball = 1.0 - smoothstep(size - px, size + px, away);
		vec2 lit = (f - seat) / size;
		float light = 0.86 - 0.34 * dot(lit, vec2(0.62, 0.78)) - 0.16 * dot(lit, lit);
		// Il cuore del tornio, un cerchio più chiaro in cima.
		light += is_tree ? 0.16 * (1.0 - smoothstep(0.25, 0.32 + px * 2.0, length(lit + vec2(0.16, 0.2)))) : 0.0;
		tone = mix(tone, cell.rgb * light * (0.88 + 0.24 * hash21(here + 11.0)) * 1.12, ball);
	}
	COLOR = vec4(tone, 1.0);
}
