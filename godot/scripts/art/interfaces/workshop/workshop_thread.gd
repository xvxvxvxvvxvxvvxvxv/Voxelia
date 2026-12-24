class_name WorkshopThread
extends RefCounted
## Il filo rosso della Bottega: lega un cartellino alla cosa di cui parla, con uno spillo d'ottone in fondo.


static func draw(on: Control, start: Vector2, end: Vector2, slack: float = 16.0) -> void:
	var line: PackedVector2Array = []
	for i: int in 25:
		var along: float = i / 24.0
		line.append(start.lerp(end, along) + Vector2(0.0, sin(along * PI) * slack))
	on.draw_polyline(line, Color(0.2, 0.05, 0.03, 0.5), 6.0, true)
	on.draw_polyline(line, Color("e0452f"), 3.0, true)
	on.draw_circle(end, 8.0, Color("5b3a12"), true, -1.0, true)
	on.draw_circle(end, 6.0, WorkshopCraft.BRASS, true, -1.0, true)
	on.draw_circle(end - Vector2(2.0, 2.0), 2.0, Color("fff0c0"), true, -1.0, true)
