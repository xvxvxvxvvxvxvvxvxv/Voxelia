// Quello che tutti gli shader dei voxel hanno in comune: leggere gli attributi scritti da tools/voxel/mesh.mjs.
//   COLOR    colore sRGB, occlusione in alfa      UV, UV2  posto e misure della faccia in voxel
//   CUSTOM0  materia, bordi (2 bit per lato: 1 sporge, 2 rientra), bagliore, peso del vento

varying flat int v_material;
varying flat int v_edges;
varying flat float v_glow;
varying flat vec3 v_seed;
varying flat vec3 v_normal; // nel modello
varying vec3 v_cell; // posto nel modello, in voxel
varying vec3 v_side_u;
varying vec3 v_side_v;

// Il renderer Compatibility vuole i colori così come sono scritti: gli altri li vogliono lineari. Si passa OUTPUT_IS_SRGB.
vec3 to_linear(vec3 c, bool already_srgb) {
	if (already_srgb) {
		return c;
	}
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

float hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1130, 0.13787));
	p += dot(p, p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}

// Gli assi della faccia, nello stesso ordine di SIDES in mesh.mjs.
void face_axes(vec3 n, out vec3 u, out vec3 v) {
	vec3 a = abs(n);
	vec3 first = a.x > 0.5 ? vec3(0.0, 1.0, 0.0) : a.y > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 second = a.x > 0.5 ? vec3(0.0, 0.0, 1.0) : a.y > 0.5 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
	bool swapped = n.x + n.y + n.z < 0.0;
	u = swapped ? second : first;
	v = swapped ? first : second;
}

float edge_bit(int edges, int side, int kind) {
	return ((edges >> (side * 2)) & 3) == kind ? 1.0 : 0.0;
}

// Il vento sposta solo ciò che ha un peso (chiome, erba, bandiere), a scatti di un quarto di voxel: resta un mondo a blocchi.
vec3 wind_offset(vec3 world, float weight, float strength, float time) {
	float gust = 0.6 + 0.4 * sin(time * 0.31 + world.x * 0.05);
	vec2 push = vec2(sin(time * 1.7 + world.x * 0.9 + world.z * 0.4), cos(time * 1.3 + world.z * 0.8)) * gust;
	return vec3(push.x, 0.0, push.y) * weight * strength * 0.06;
}
