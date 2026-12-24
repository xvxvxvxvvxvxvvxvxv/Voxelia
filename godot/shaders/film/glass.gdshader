shader_type canvas_item;
// Il vetro davanti al filmato: bordi scuri, lampo, dissolvenza al nero, e il velo dei ricordi.

uniform float darkness : hint_range(0.0, 1.0) = 0.0;
uniform float flash = 0.0;
uniform vec3 flash_tone : source_color = vec3(1.0);
uniform float memory : hint_range(0.0, 1.0) = 0.0;
uniform vec3 memory_tone : source_color = vec3(0.62, 0.55, 0.85);
uniform float foot = 0.0; // quanto si scurisce in basso, sotto il testo
uniform float head = 0.0; // quanto si scurisce in alto, dietro un titolo

void fragment() {
	vec3 color = texture(TEXTURE, UV).rgb;
	vec2 out_way = (UV - 0.5) * vec2(1.0, 0.9);
	float edge = smoothstep(0.28, 0.78, length(out_way) * mix(1.0, 1.45, memory));
	float grey = dot(color, vec3(0.3, 0.59, 0.11));
	color = mix(color, mix(vec3(grey), color, 0.45) * mix(vec3(1.0), memory_tone * 1.5, 0.55), memory);
	color *= 1.0 - edge * mix(0.45, 0.92, memory);
	color *= 1.0 - foot * smoothstep(0.62, 0.95, UV.y) * 0.72;
	color *= 1.0 - head * mix(vec3(0.42, 0.5, 0.56), vec3(0.12), smoothstep(0.38, 0.72, UV.y));
	color = mix(color, flash_tone, clamp(flash, 0.0, 1.0));
	COLOR = vec4(color * (1.0 - darkness), 1.0);
}
