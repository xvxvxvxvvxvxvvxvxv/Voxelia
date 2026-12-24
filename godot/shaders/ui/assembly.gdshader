shader_type spatial;
// Un modello a voxel che si monta un blocco alla volta, dal basso. Dove manca un pezzo si vede dentro: legno grezzo, non dipinto.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "../voxel.gdshaderinc"

uniform float built = 1.0; // da 0 a 1
uniform float base = 0.0; // il piede e l'altezza del modello, in metri
uniform float tall = 1.0;
uniform float chunk = 16.0; // il lato di un blocco, in voxel
uniform vec3 raw_wood : source_color = vec3(0.86, 0.68, 0.45);

void vertex() {
	v_material = int(CUSTOM0.r * 255.0 + 0.5) & 31;
	v_edges = int(CUSTOM0.g * 255.0 + 0.5);
	v_glow = CUSTOM0.b;
	v_cell = VERTEX * 20.0;
	v_normal = NORMAL;
	COLOR.rgb = to_linear(COLOR.rgb, OUTPUT_IS_SRGB);
}

void fragment() {
	vec3 cell = floor(v_cell - v_normal * 0.5 + 0.001);
	vec3 part = floor(cell / chunk);
	float order = ((part.y + 0.5) * chunk / 20.0 - base) / tall * 0.72 + hash31(part + 11.0) * 0.26;
	if (order > built) {
		discard;
	}
	float grain = hash31(cell) - 0.5;
	vec4 side = vec4(UV.x, UV2.x - UV.x, UV.y, UV2.y - UV.y);
	vec4 out_edge = vec4(edge_bit(v_edges, 0, 1), edge_bit(v_edges, 1, 1), edge_bit(v_edges, 2, 1), edge_bit(v_edges, 3, 1));
	vec4 on_edge = (1.0 - smoothstep(vec4(0.15), vec4(1.0), side)) * out_edge;
	vec3 color = COLOR.rgb * (1.0 + grain * 0.12) * mix(0.55, 1.0, smoothstep(0.0, 1.0, COLOR.a));
	color = mix(color, color * 1.3 + 0.015, max(max(on_edge.x, on_edge.y), max(on_edge.z, on_edge.w)) * 0.4);
	ALBEDO = FRONT_FACING ? color : raw_wood * (0.92 + 0.16 * hash31(vec3(floor(cell.y / 3.0), 1.0, 2.0)));
	ROUGHNESS = 0.8;
	SPECULAR = 0.35;
	EMISSION = FRONT_FACING ? COLOR.rgb * v_glow * 1.5 : vec3(0.0);
}
