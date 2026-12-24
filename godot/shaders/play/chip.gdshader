shader_type spatial;
// Un cubetto che salta via: un colore pieno, che brilla solo se è magia o fuoco (alfa sopra 1).
render_mode diffuse_burley;

#include "../voxel.gdshaderinc"

void vertex() {
	COLOR.rgb = to_linear(COLOR.rgb, OUTPUT_IS_SRGB);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.85;
	EMISSION = COLOR.rgb * max(0.0, COLOR.a - 1.0) * 2.0;
}
