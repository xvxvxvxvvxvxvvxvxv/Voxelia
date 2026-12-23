shader_type canvas_item;
// Ogni pixel della tela diventa un punto tessuto: filo tondo, tinta un po' diversa a ogni giro e pieghe leggere del telo.
uniform sampler2D cloth : filter_nearest, repeat_disable;
uniform float folds = 0.0; // quanto si vedono le pieghe di un telo appeso
uniform float weave_line = 0.0; // sopra questa riga il telo non è ancora tessuto
uniform vec4 warp : source_color = vec4(0.86, 0.79, 0.63, 1.0);

float hash21(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1130));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 17.0);
}

float noise1(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(hash21(vec2(i, 3.0)), hash21(vec2(i + 1.0, 3.0)), f * f * (3.0 - 2.0 * f));
}

void fragment() {
	vec2 size = vec2(textureSize(cloth, 0));
	vec2 place = UV * size;
	vec2 stitch = floor(place);
	vec2 inside = place - stitch;
	vec4 thread = texelFetch(cloth, ivec2(stitch), 0);
	// Lo spessore del filo si perde quando i punti diventano più piccoli di due pixel.
	float close_up = clamp(1.0 / max(fwidth(place.x), 0.001) - 1.4, 0.0, 1.0);
	// Le file sono sfalsate di mezzo punto, come in un arazzo a coste.
	float across = abs(inside.y - 0.5) * 2.0;
	float along = abs(fract(place.x + 0.5 * mod(stitch.y, 2.0)) - 0.5) * 2.0;
	float round_thread = (1.0 - 0.22 * across * across) * (1.0 - 0.15 * smoothstep(0.55, 1.0, along));
	vec3 tone = thread.rgb * mix(0.92, round_thread, close_up);
	// Bagni di tinta diversi: file più chiare e più scure, e qualche filo che spicca.
	tone *= 0.965 + 0.07 * noise1(stitch.y * 0.23) + 0.05 * (hash21(vec2(floor(place.x / 5.0 + hash21(vec2(stitch.y, 1.0)) * 5.0), stitch.y)) - 0.5);
	tone *= 1.0 + folds * (sin(UV.x * 21.0 + sin(UV.y * 2.0) * 0.5) * 0.6 + sin(UV.x * 47.0 + 1.3) * 0.4);
	vec4 result = vec4(tone * 1.06, thread.a);
	// Sopra la fila che si sta tessendo c'è solo l'ordito.
	float missing = weave_line - stitch.y;
	if (missing > 0.0) {
		float bare = step(0.5, mod(stitch.x, 2.0)) * (1.0 - smoothstep(6.0, 20.0, missing));
		result = vec4(warp.rgb * round_thread, bare);
	}
	COLOR = result * vec4(1.0, 1.0, 1.0, COLOR.a);
}
