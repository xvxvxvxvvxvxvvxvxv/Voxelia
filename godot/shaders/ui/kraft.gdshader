shader_type canvas_item;
// Cartoncino da pacchi: fibre, macchie leggere e bordo tagliato a mano. Il colore di base è quello del nodo.
uniform vec2 sheet = vec2(400.0, 200.0); // misura in pixel
uniform float ragged = 2.0;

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

void fragment() {
	vec2 p = UV * sheet;
	float fibre = noise2(vec2(p.x * 0.05, p.y * 0.9)) * 0.5 + noise2(vec2(p.x * 0.7, p.y * 0.12)) * 0.5;
	float speck = step(0.93, noise2(p * 0.35)) * 0.10;
	float cloud = noise2(p * 0.012) - 0.5;
	vec3 tone = COLOR.rgb * (0.95 + 0.10 * fibre + 0.10 * cloud - speck);
	vec2 rim = min(p, sheet - p);
	float edge = min(rim.x, rim.y) - (noise2(p * 0.09) + noise2(p * 0.4) * 0.5) * ragged;
	tone *= mix(0.84, 1.0, smoothstep(0.0, 9.0, edge));
	COLOR = vec4(tone, COLOR.a * smoothstep(0.0, 1.2, edge));
}
