shader_type canvas_item;
// Un campione di colore: un ritaglio di stoffa con il bordo a zigzag e la cucitura, o un tassello di legno verniciato.
// Il colore è quello del nodo.
uniform vec2 box = vec2(44.0, 44.0); // misura in pixel
uniform bool cloth = false;
uniform bool nothing = false; // il campione vuoto: si vede solo il posto, segnato a matita
uniform float seed = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1130) + seed);
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 17.0);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float tooth(float along) {
	return abs(fract(along / 7.0) - 0.5) * 2.0;
}

float rounded(vec2 p, vec2 half_box, float radius) {
	vec2 q = abs(p) - half_box + radius;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
	vec2 p = UV * box;
	vec2 rim = min(p, box - p);
	if (nothing) {
		float edge = abs(rounded(p - box * 0.5, box * 0.5 - 3.0, 6.0));
		float dash = step(0.4, fract((p.x + p.y) / 9.0));
		float slash = abs((p.x - 9.0) * (box.y - 18.0) + (p.y - box.y + 9.0) * (box.x - 18.0)) / length(box - 18.0);
		float inside = step(9.0, rim.x) * step(9.0, rim.y);
		float ink = max((1.0 - smoothstep(0.8, 1.8, edge)) * dash, (1.0 - smoothstep(1.0, 2.0, slash)) * inside);
		COLOR = vec4(0.18, 0.11, 0.07, ink * 0.75);
	} else if (cloth) {
		float bite = min(rim.x - tooth(p.y) * 3.0, rim.y - tooth(p.x) * 3.0);
		vec2 thread = fract(p / 3.0) - 0.5;
		float over = step(0.5, fract((floor(p.x / 3.0) + floor(p.y / 3.0)) * 0.5));
		float weave = mix(abs(thread.x), abs(thread.y), over);
		vec3 tone = COLOR.rgb * (1.09 - 0.30 * weave) * (0.93 + 0.12 * noise2(p * 0.16));
		float seam = min(rim.x, rim.y);
		float stitch = step(abs(seam - 7.5), 0.8) * step(0.42, fract((rim.x < rim.y ? p.y : p.x) / 6.5));
		tone = mix(tone, dot(COLOR.rgb, vec3(0.3, 0.6, 0.1)) > 0.55 ? tone * 0.55 : tone * 1.4 + 0.16, stitch * 0.8);
		COLOR = vec4(tone, smoothstep(0.0, 1.0, bite));
	} else {
		float shape = rounded(p - box * 0.5, box * 0.5, 6.0);
		float grain = noise2(vec2(p.x * 0.07, p.y * 0.85)) * 0.6 + noise2(vec2(p.x * 0.2, p.y * 2.3)) * 0.4;
		vec3 tone = COLOR.rgb * (0.88 + 0.20 * grain);
		float side = smoothstep(box.y - 8.0, box.y - 7.0, p.y);
		tone = mix(tone, COLOR.rgb * 0.62, side);
		tone += 0.10 * (1.0 - smoothstep(1.0, 3.0, p.y));
		COLOR = vec4(tone, 1.0 - smoothstep(-1.0, 0.0, shape));
	}
}
