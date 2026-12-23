// Vetro piombato: quello che hanno in comune il rosone, le bifore, il quadrante della vita e la bussola.
const float TAU_ = 6.28318530718;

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

// Il vetro soffiato: striature, spessore che cambia, bollicine. p in pixel.
float blown(vec2 p, float pane) {
	vec2 q = p + pane * 37.0;
	float turn = hash21(vec2(pane, 4.0)) * TAU_;
	vec2 lean = vec2(cos(turn), sin(turn));
	float streak = noise2(vec2(dot(q, lean) * 0.012, dot(q, vec2(-lean.y, lean.x)) * 0.10));
	float thick = noise2(q * 0.021);
	float bubble = smoothstep(0.86, 0.97, noise2(q * 0.21)) * 0.35;
	return 0.58 + 0.42 * streak + 0.38 * (thick - 0.5) + bubble;
}

// Il listello di piombo: scuro, con un filo di luce sul bordo che guarda in alto a sinistra. d è la distanza dal bordo in pixel.
vec3 leaded(float d, float wide, vec2 slope) {
	float bulge = 1.0 - abs(clamp(d / wide, 0.0, 1.0) * 2.0 - 1.0);
	float shine = clamp(dot(normalize(slope + 0.0001), normalize(vec2(0.6, 0.8))), -1.0, 1.0);
	float facing = d < wide * 0.5 ? 1.0 : -1.0;
	return vec3(0.035, 0.035, 0.05) + vec3(0.42, 0.42, 0.50) * pow(max(0.0, shine * facing), 2.0) * bulge * 0.65 + vec3(0.06) * bulge;
}

// Quattro prove per pixel, ruotate: i bordi del piombo restano lisci anche a 720p.
const vec2 TAPS[4] = { vec2(-0.125, -0.375), vec2(0.375, -0.125), vec2(0.125, 0.375), vec2(-0.375, 0.125) };
