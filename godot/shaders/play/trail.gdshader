shader_type spatial;
// Gesso: pieno verso la punta della lama, rigato verso il manico, consumato in coda.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "../voxel.gdshaderinc"

void vertex() {
	COLOR.rgb = to_linear(COLOR.rgb, OUTPUT_IS_SRGB);
}

void fragment() {
	float line = hash31(vec3(floor(UV.x * 15.0), 2.0, 7.0));
	float body = smoothstep(0.05, 0.5, UV.x) * mix(0.72, 1.0, line);
	ALBEDO = COLOR.rgb * 1.25;
	ALPHA = clamp(body * smoothstep(0.0, 0.4, UV.y - (1.0 - UV.x) * 0.3 * line), 0.0, 1.0) * 0.95;
}
