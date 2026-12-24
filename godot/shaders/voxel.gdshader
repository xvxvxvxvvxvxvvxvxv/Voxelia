shader_type spatial;
// I voxel con la luce vera: ogni cubetto si distingue da vicino, e da lontano la grana sfuma invece di sfarfallare.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "voxel.gdshaderinc"

// Per materia (gli stessi numeri di MATERIAL in griglia.mjs): ruvidità, metallo, riflesso, grana per voxel.
uniform vec4 look[20];
// Per materia: usura dei bordi, macchie larghe, smusso dei bordi, giunto fra i cubetti.
uniform vec4 wear[20];
// Dove il plastico è tagliato (la cima delle rocce): ogni regione lo colora a modo suo.
uniform vec3 cut_color : source_color = vec3(0.09, 0.07, 0.06);
uniform float cut_light = 0.0;
uniform float cut_grain = 0.0;
uniform float occlusion = 0.62;
uniform float wind = 1.0;
uniform float glow = 1.0;
// Quanto è sera: le finestre di chi è in casa (luce 2 su 255) si accendono.
uniform float evening = 0.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float saturation = 1.0;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;

// Il suolo di una zona cambia tinta da casella a casella (muschio, prato fiorito): una mappa grande quanto la zona, che sfuma da sola.
uniform sampler2D soil_tint : hint_default_white, filter_linear, repeat_disable;
// Il lato della zona in metri. Zero: niente tinte.
uniform float soil_extent = 0.0;

// Un lampo di colore su un corpo intero (chi viene colpito, chi brilla): la forza è l'alfa.
instance uniform vec4 flash : source_color = vec4(0.0);
// Chi svanisce se ne va un cubetto alla volta: 0 c'è tutto, 1 non c'è più. Il bordo brilla del colore del lampo.
instance uniform float vanish = 0.0;
// Il punto da tenere in vista (l'eroe) e il raggio del foro, in metri: chiome e muri che stanno in mezzo si aprono. Zero: niente foro.
uniform vec4 opening = vec4(0.0);
// Fin dove scende il foro sotto quel punto, e quanto davanti all'eroe si ferma. Un tronco lascia il ceppo; di una roccia, che dentro è vuota,
// non deve restare niente.
uniform float opening_depth = 0.35;
uniform float opening_front = 1.1;
// Le tinte di chi si veste (l'eroe): i tre bit alti della materia dicono quale prende il vertice, che allora porta solo la sfumatura.
// Sono colori sRGB così come si scrivono, uno per istanza: ogni pezzo ha i suoi e il materiale resta uno per tutto il mondo.
instance uniform vec3 dye_skin = vec3(0.945, 0.761, 0.490);
instance uniform vec3 dye_hair = vec3(0.353, 0.227, 0.118);
instance uniform vec3 dye_eyes = vec3(0.165, 0.165, 0.196);
instance uniform vec3 dye_tunic = vec3(0.227, 0.431, 0.647);
instance uniform vec3 dye_trousers = vec3(0.200, 0.200, 0.267);
instance uniform vec3 dye_cape = vec3(0.659, 0.188, 0.227);
instance uniform vec3 dye_rarity = vec3(0.784, 0.800, 0.831);

varying vec3 v_world;

vec3 dyed(int slot, vec3 tone) {
	vec3 dye = slot == 1 ? dye_skin : slot == 2 ? dye_hair : slot == 3 ? dye_eyes : slot == 4 ? dye_tunic : slot == 5 ? dye_trousers : slot == 6 ? dye_cape : dye_rarity;
	vec3 color = dye * tone * 2.0; // 0,5 nel vertice è il colore pieno
	float over = max(max(color.r, color.g), max(color.b, 1.0));
	return mix(color / over, vec3(1.0), 1.0 - 1.0 / over); // troppo chiaro va verso il bianco, non verso un'altra tinta
}

void vertex() {
	v_material = int(CUSTOM0.r * 255.0 + 0.5);
	if (v_material > 31) {
		COLOR.rgb = dyed(v_material >> 5, COLOR.rgb);
		v_material &= 31;
	}
	v_edges = int(CUSTOM0.g * 255.0 + 0.5);
	v_glow = CUSTOM0.b;
	v_cell = VERTEX * 20.0;
	v_normal = NORMAL;
	v_seed = floor(MODEL_MATRIX[3].xyz * 3.7);
	vec3 u;
	vec3 v;
	face_axes(NORMAL, u, v);
	v_side_u = MODELVIEW_NORMAL_MATRIX * u;
	v_side_v = MODELVIEW_NORMAL_MATRIX * v;
	COLOR.rgb = to_linear(COLOR.rgb, OUTPUT_IS_SRGB);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (CUSTOM0.a > 0.0) {
		VERTEX += (inverse(MODEL_MATRIX) * vec4(wind_offset(v_world, CUSTOM0.a, wind, TIME), 0.0)).xyz;
	}
	v_side_u = normalize(v_side_u);
	v_side_v = normalize(v_side_v);
}

void fragment() {
	vec4 surface = look[v_material];
	bool cut = v_material == 19;
	vec4 age = wear[v_material];
	vec2 place = UV;
	vec2 pixel = fwidth(place);
	float near = 1.0 - smoothstep(0.30, 0.95, max(pixel.x, pixel.y)); // quanto i singoli voxel si vedono

	// Ogni voxel ha la sua sfumatura; le macchie larghe coprono 5-6 voxel.
	vec3 cell = floor(v_cell - v_normal * 0.5 + 0.001);
	float grain = hash31(cell + v_seed) - 0.5;
	float patch_tone = hash31(floor(cell / 5.0) + v_seed + 7.0) - 0.5;
	vec3 color = (cut ? cut_color : COLOR.rgb) * tint;
	if (v_material == 10 && soil_extent > 0.0) {
		color *= texture(soil_tint, v_world.xz / soil_extent).rgb;
	}
	if (cut && cut_grain > 0.0) {
		// Venature lunghe, larghe un voxel: il taglio sembra un pezzo di legno.
		vec2 p = floor(v_world.xz * 20.0);
		float bend = sin(p.x * 0.013 + 1.7) * 9.0 + sin(p.x * 0.041 + p.y * 0.01) * 3.0;
		float ring = sin((p.y + bend) * 0.55) * 0.5 + 0.5;
		color *= 1.0 - cut_grain * (0.55 * ring * ring + 0.45 * hash31(vec3(floor(p.x / 14.0), p.y, 3.0)));
	}
	color *= 1.0 + grain * surface.w * mix(0.35, 1.0, near) + patch_tone * age.y;

	// Bordi: distanza da ognuno dei quattro lati della faccia, in voxel.
	vec4 side = vec4(place.x, UV2.x - place.x, place.y, UV2.y - place.y);
	vec4 out_edge = vec4(edge_bit(v_edges, 0, 1), edge_bit(v_edges, 1, 1), edge_bit(v_edges, 2, 1), edge_bit(v_edges, 3, 1));
	vec4 on_edge = (1.0 - smoothstep(vec4(0.15), vec4(1.0), side)) * out_edge;
	float edge = max(max(on_edge.x, on_edge.y), max(on_edge.z, on_edge.w));
	float chipped = step(0.35, hash31(cell * 1.7 + 3.0));
	color = mix(color, color * 1.35 + 0.015, edge * age.x * mix(0.45, 1.0, chipped));

	float shade = mix(1.0 - occlusion, 1.0, smoothstep(0.0, 1.0, COLOR.a));
	color *= mix(1.0, shade, 0.65);
	color = mix(vec3(dot(color, vec3(0.2126, 0.7152, 0.0722))), color, saturation);

	// Smusso: vicino al bordo la normale si piega verso la faccia accanto, e lo spigolo prende la luce.
	vec4 bend = (1.0 - smoothstep(vec4(0.0), vec4(0.34), side)) * out_edge * age.z;
	vec2 inside = abs(fract(place) - 0.5) * 2.0;
	vec2 seam = smoothstep(vec2(0.80), vec2(1.0), inside) * sign(fract(place) - 0.5) * age.w;
	vec3 normal = NORMAL + near * (v_side_u * (bend.y - bend.x + seam.x) + v_side_v * (bend.w - bend.z + seam.y));

	float up = clamp((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, 0.0, 1.0);
	float wet = wetness * up;
	ALBEDO = color * mix(1.0, 0.62, wet);
	NORMAL = normalize(normal);
	ROUGHNESS = mix(clamp(surface.x + grain * 0.12, 0.04, 1.0), 0.12 + 0.25 * step(0.0, patch_tone), wet);
	METALLIC = surface.y;
	SPECULAR = surface.z;
	AO = shade;
	AO_LIGHT_AFFECT = 0.25;
	EMISSION = COLOR.rgb * v_glow * glow * 6.0 + (cut ? color * cut_light : vec3(0.0));
	if (evening > 0.0 && abs(v_glow * 255.0 - 2.0) < 0.5) {
		EMISSION = vec3(1.0, 0.36, 0.07) * evening * (0.42 + 0.2 * hash31(floor(cell / 5.0)));
	}
	ALBEDO = mix(ALBEDO, flash.rgb, flash.a);
	EMISSION += flash.rgb * flash.a * 0.08;
	if (vanish > 0.0) {
		float luck = hash31(cell * 1.3 + 31.0);
		if (luck < vanish) {
			discard;
		}
		EMISSION += flash.rgb * (1.0 - smoothstep(0.0, 0.14, luck - vanish)) * 5.0;
	}

	// Il foro è a voxel interi e ha il bordo sbocconcellato, come un pezzo tolto dal plastico. Le ombre restano: il bosco è ancora lì.
	if (opening.w > 0.0 && !IN_SHADOW_PASS) {
		vec3 block = (floor(v_world * 20.0 - (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz * 0.5) + 0.5) / 20.0;
		vec3 line = opening.xyz - CAMERA_POSITION_WORLD;
		float far = length(line);
		vec3 to_block = block - CAMERA_POSITION_WORLD;
		float along = dot(to_block, line / far);
		float aside = length(to_block - line / far * along);
		float rim = opening.w * (0.93 + 0.14 * hash31(floor(block * 5.0)));
		if (aside < rim && along < far - opening_front && block.y > opening.y - opening_depth) {
			discard;
		}
	}
}
