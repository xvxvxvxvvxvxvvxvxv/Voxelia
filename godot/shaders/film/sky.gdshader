shader_type sky;
// Il cielo dei filmati: sfuma dall'orizzonte allo zenit, con stelle e luna quadrate come tutto il resto del mondo.

uniform vec3 zenith : source_color = vec3(0.2, 0.4, 0.7);
uniform vec3 horizon : source_color = vec3(0.8, 0.7, 0.6);
uniform vec3 halo : source_color = vec3(1.0, 0.7, 0.4);
uniform float halo_force = 0.0;
uniform vec3 star_way = vec3(0.0, 0.5, -1.0); // il sole o la luna
uniform vec3 disc : source_color = vec3(1.0);
uniform float disc_side = 0.0; // mezzo lato, in radianti; zero: non si vede
uniform float stars = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void sky() {
	float up = EYEDIR.y;
	vec3 color = mix(horizon, zenith, pow(clamp(up * 1.5, 0.0, 1.0), 0.62));
	vec3 way = normalize(star_way);
	float near = max(dot(EYEDIR, way), 0.0);
	color += halo * halo_force * (pow(near, 6.0) * 0.45 + pow(near, 60.0) * 0.8);
	if (stars > 0.0 && up > 0.0) {
		vec2 place = vec2(atan(EYEDIR.x, -EYEDIR.z), asin(clamp(up, -1.0, 1.0))) * 46.0;
		vec2 cell = floor(place);
		float luck = hash21(cell);
		vec2 inside = abs(fract(place) - vec2(0.3 + 0.4 * hash21(cell + 7.0), 0.3 + 0.4 * hash21(cell + 13.0)));
		float side = 0.035 + 0.05 * hash21(cell + 3.0);
		if (luck > 0.8 && max(inside.x, inside.y) < side) {
			float twinkle = 0.7 + 0.3 * sin(TIME * (1.0 + luck * 3.0) + luck * 60.0);
			color += vec3(0.85, 0.9, 1.0) * stars * twinkle * smoothstep(0.02, 0.3, up) * (luck > 0.95 ? 2.2 : 0.9);
		}
	}
	if (disc_side > 0.0) {
		vec3 side = normalize(cross(way, vec3(0.0, 1.0, 0.0)));
		vec3 top = cross(side, way);
		vec2 at = vec2(dot(EYEDIR, side), dot(EYEDIR, top)) / disc_side;
		// Un disco a gradini: sette cubetti di lato, senza gli angoli.
		vec2 step_at = floor(at * 3.5 + 0.5);
		if (dot(EYEDIR, way) > 0.0 && max(abs(at.x), abs(at.y)) < 1.0 && dot(step_at, step_at) < 12.0) {
			color = disc * (0.86 + 0.14 * hash21(step_at + 20.0));
		}
	}
	COLOR = color;
}
