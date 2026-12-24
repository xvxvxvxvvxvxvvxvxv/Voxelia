shader_type canvas_item;
// Aiuta chi distingue male i colori: quello che andrebbe perso in un colore si sposta su quelli che si vedono (metodo di Fidaner).
uniform sampler2D screen : hint_screen_texture, filter_nearest, repeat_disable;
uniform int kind = 0; // 1 protanopia, 2 deuteranopia, 3 tritanopia

vec3 seen(vec3 c) {
	vec3 l = mat3(vec3(17.8824, 3.45565, 0.0299566), vec3(43.5161, 27.1554, 0.184309), vec3(4.11935, 3.86714, 1.46709)) * c;
	if (kind == 1) {
		l.x = 2.02344 * l.y - 2.52581 * l.z;
	} else if (kind == 2) {
		l.y = 0.494207 * l.x + 1.24827 * l.z;
	} else {
		l.z = -0.395913 * l.x + 0.801109 * l.y;
	}
	return mat3(vec3(0.0809444479, -0.0102485335, -0.000365296938), vec3(-0.130504409, 0.0540193266, -0.00412161469), vec3(0.116721066, -0.113614708, 0.693511405)) * l;
}

void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	vec3 lost = c - seen(c);
	vec3 moved = kind == 3 ? vec3(lost.r + 0.7 * lost.b, lost.g + 0.7 * lost.b, 0.0) : vec3(0.0, lost.g + 0.7 * lost.r, lost.b + 0.7 * lost.r);
	COLOR = vec4(clamp(c + moved, 0.0, 1.0), 1.0);
}
