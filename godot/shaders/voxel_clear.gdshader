shader_type spatial;
// Acqua e vetro a voxel.
render_mode cull_back, diffuse_burley, specular_schlick_ggx, depth_draw_always;

#include "voxel.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.03, 0.17, 0.28);
uniform vec3 foam : source_color = vec3(0.86, 0.95, 0.98);
uniform float clarity : hint_range(0.0, 1.0) = 0.55;
uniform float flow = 1.0;
uniform float glow = 1.0;

varying vec3 v_world;

void vertex() {
	v_material = int(CUSTOM0.r * 255.0 + 0.5);
	v_edges = int(CUSTOM0.g * 255.0 + 0.5);
	v_glow = CUSTOM0.b;
	v_cell = VERTEX * 20.0;
	v_normal = NORMAL;
	v_seed = vec3(0.0);
	v_side_u = vec3(0.0);
	v_side_v = vec3(0.0);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	COLOR.rgb = to_linear(COLOR.rgb, OUTPUT_IS_SRGB);
}

void fragment() {
	bool water = v_material == 18;
	vec3 world_normal = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec2 cell = floor(v_world.xz * 20.0 + 0.001) / 20.0; // le onde vanno a scatti di un voxel
	float t = TIME * flow;
	float a = sin(cell.x * 5.1 + t * 1.3) + sin(cell.y * 6.3 - t * 1.1) + sin((cell.x + cell.y) * 3.7 + t * 0.7);
	float b = cos(cell.x * 4.3 - t * 0.9) + cos(cell.y * 5.7 + t * 1.4);
	vec3 color = COLOR.rgb;
	float alpha = clarity;
	if (water && world_normal.y > 0.5) {
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(a * 0.045, 1.0, b * 0.05)), 0.0)).xyz);
		vec4 side = vec4(UV.x, UV2.x - UV.x, UV.y, UV2.y - UV.y);
		vec4 wall = vec4(edge_bit(v_edges, 0, 2), edge_bit(v_edges, 1, 2), edge_bit(v_edges, 2, 2), edge_bit(v_edges, 3, 2));
		vec4 shore = step(side, vec4(1.0 + 0.8 * step(0.4, sin(a * 2.0 + t)))) * wall;
		float edge = max(max(shore.x, shore.y), max(shore.z, shore.w));
		float spark = step(2.55, a + 0.35 * b);
		color = mix(mix(deep, color, 0.5 + 0.14 * a), foam, max(edge * 0.75, spark * 0.55));
		alpha = mix(mix(0.92, 0.7, clarity), 0.95, max(edge, spark));
	}
	ALBEDO = color;
	ALPHA = alpha;
	ROUGHNESS = water ? 0.08 : 0.05;
	METALLIC = 0.0;
	SPECULAR = 0.6;
	EMISSION = COLOR.rgb * v_glow * glow * 5.0;
}
