shader_type canvas_item;
// Un'asse di legno vista di fronte: venature lunghe, un nodo, il bordo smussato che prende la luce da sopra. Il colore di base è quello del nodo.
uniform vec2 sheet = vec2(400.0, 120.0); // misura in pixel
uniform vec3 dark_tone : source_color = vec3(0.753, 0.561, 0.322);
uniform float round_px = 10.0;
uniform float bevel = 7.0; // quanto è largo lo smusso, in pixel
uniform float upright = 0.0; // 1 = le venature vanno dall'alto in basso
uniform float hollow = 0.0; // più di zero: è una cornice larga così, in pixel, e in mezzo non c'è niente
uniform float seed = 0.0;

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

// La distanza dal bordo di un rettangolo arrotondato: negativa dentro.
float rounded(vec2 p, vec2 half_size, float r) {
	vec2 q = abs(p) - half_size + r;
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
}

float grain(vec2 p) {
	float bend = noise2(p * vec2(0.004, 0.02)) * 5.0;
	float rings = 0.5 + 0.5 * sin((p.y * 0.05 + bend) * 6.2831);
	float pores = noise2(vec2(p.x * 0.05, p.y * 0.9));
	return clamp(rings * rings * 0.5 + pores * 0.42, 0.0, 1.0);
}

void fragment() {
	vec2 p = UV * sheet;
	vec2 middle = p - sheet * 0.5;
	float away = rounded(middle, sheet * 0.5, round_px);
	bool flat_way = upright < 0.5;
	if (hollow > 0.0) {
		float inner = -rounded(middle, sheet * 0.5 - hollow, round_px * 0.6);
		// Agli angoli le assi lunghe passano davanti: le venature girano con l'asse.
		flat_way = abs(middle.y) > sheet.y * 0.5 - hollow;
		away = max(away, inner);
	}
	vec2 way = (flat_way ? p : p.yx) + seed * 137.0;
	vec3 tone = mix(COLOR.rgb, dark_tone, grain(way));
	vec2 slope = vec2(dFdx(away), dFdy(away));
	float rim = 1.0 - smoothstep(0.0, bevel, -away);
	float facing = dot(normalize(slope + vec2(0.0001)), normalize(vec2(-0.45, -1.0)));
	tone *= 1.0 + rim * (facing > 0.0 ? 0.26 : 0.42) * facing;
	COLOR = vec4(tone, COLOR.a * (1.0 - smoothstep(-0.7, 0.7, away)));
}
