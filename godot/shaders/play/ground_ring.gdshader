shader_type spatial;
// Vernice sul terreno, a voxel interi. È un avviso: sta sopra l'erba bassa ma sotto i corpi, che devono restare leggibili.
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;

#include "../voxel.gdshaderinc"

uniform vec4 paint : source_color = vec4(0.84, 0.19, 0.12, 1.0);
uniform float radius = 1.0;
// Sopra zero: una corsia lunga così, da -lunghezza/2 a +lunghezza/2.
uniform float lane = 0.0;
uniform float fill : hint_range(0.0, 1.0) = 0.0;
uniform float dashes = 0.0;
uniform float strength : hint_range(0.0, 1.0) = 1.0;

varying vec3 v_local;

void vertex() {
	v_local = VERTEX;
	// Verso chi guarda di mezzo metro, solo in profondità: i ciuffi non bucano il segno, gambe e tronchi sì.
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 nearer = PROJECTION_MATRIX * vec4(seen.xyz - normalize(seen.xyz) * 0.5, 1.0);
	POSITION = PROJECTION_MATRIX * seen;
	POSITION.z = nearer.z / nearer.w * POSITION.w;
}

void fragment() {
	vec2 p = (floor(v_local.xz * 20.0) + 0.5) / 20.0;
	float edge;
	float filled;
	float inside;
	if (lane > 0.0) {
		float along = (p.y + lane * 0.5) / lane;
		inside = step(abs(p.x), radius) * step(0.0, along) * step(along, 1.0);
		edge = inside * step(radius - 0.1, abs(p.x));
		filled = inside * step(along, fill);
	} else {
		float d = length(p);
		inside = step(d, radius);
		edge = inside * step(radius - 0.1, d);
		filled = inside * step(d, radius * fill);
		if (dashes > 0.0) {
			edge *= step(0.42, fract(atan(p.y, p.x) / TAU * dashes + TIME * 0.12));
		}
	}
	float grain = 0.82 + 0.18 * hash31(vec3(floor(v_local.xz * 20.0), 5.0));
	ALBEDO = paint.rgb * grain;
	ALPHA = max(edge * 0.95, max(filled * 0.3, inside * (dashes > 0.0 ? 0.0 : 0.08))) * strength * paint.a;
}
