class_name TrendMark
extends Control
## Meglio o peggio di quello che si indossa: freccia piena in su, freccia vuota in giù. Si capisce anche senza i colori.

var gap: int = 0
var tone := Color.WHITE


func _init(difference: int, color: Color, side: float = 26.0) -> void:
	gap = difference
	tone = color
	custom_minimum_size = Vector2(side, side)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_on(self, size * 0.5, minf(size.x, size.y) * 0.42, gap, tone)


static func draw_on(canvas: CanvasItem, at: Vector2, radius: float, difference: int, color: Color) -> void:
	if difference == 0:
		return
	var up: float = 1.0 if difference > 0 else -1.0
	var points: PackedVector2Array = []
	for corner: Vector2 in [Vector2(0.0, -1.0), Vector2(1.0, 0.15), Vector2(0.42, 0.15), Vector2(0.42, 1.0), Vector2(-0.42, 1.0), Vector2(-0.42, 0.15), Vector2(-1.0, 0.15)]:
		points.append(at + corner * Vector2(radius, radius * up))
	if up > 0.0:
		canvas.draw_colored_polygon(points, color)
	else:
		points.append(points[0])
		points.append(points[1])
		canvas.draw_polyline(points, color, maxf(2.0, radius * 0.24), true)
