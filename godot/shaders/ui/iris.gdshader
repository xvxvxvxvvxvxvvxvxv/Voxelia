shader_type canvas_item;
// L'iride dei passaggi: tutto scuro tranne un cerchio, con un filo di ottone sul bordo mentre si muove.

uniform vec2 middle = vec2(0.5); // sullo schermo, da 0 a 1
uniform float radius = 2.0; // in altezze di schermo
uniform vec2 screen = vec2(1920.0, 1080.0);
uniform vec4 dark : source_color = vec4(0.07, 0.045, 0.03, 1.0);
uniform vec4 rim : source_color = vec4(0.85, 0.643, 0.255, 1.0);

void fragment() {
	vec2 away = (UV - middle) * screen / screen.y;
	float gap = length(away) - radius;
	float soft = 1.5 / screen.y;
	float outside = smoothstep(-soft, soft, gap);
	float edge = smoothstep(0.0075, 0.0055, abs(gap - 0.005)) * step(0.001, radius);
	COLOR = vec4(mix(dark.rgb, rim.rgb, edge), max(outside, edge * outside));
}
