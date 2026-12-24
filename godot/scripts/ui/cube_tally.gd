class_name CubeTally
extends Control
## Un conto in cubetti di legno verniciato: quanti ne sono stati fatti su quanti ne servono. Si rimpiccioliscono per stare nella riga.

const GAP: float = 5.0

var paint: Color
var _done: int = 0
var _needed: int = 1
var _cube: float


func _init(done: int, needed: int, color: Color, side: float = 26.0) -> void:
	paint = color
	_cube = side
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	set_count(done, needed)


func set_count(done: int, needed: int) -> void:
	_needed = maxi(1, needed)
	_done = clampi(done, 0, _needed)
	custom_minimum_size = Vector2(minf(_needed * (_cube + GAP), 330.0), _cube + 4.0)
	queue_redraw()


func _draw() -> void:
	var step: float = minf(_cube + GAP, size.x / _needed)
	var wide: float = step - minf(GAP, step * 0.2)
	var top: float = (size.y - _cube) * 0.5
	for i: int in _needed:
		var box := Rect2(i * step, top, wide, _cube)
		if i < _done:
			draw_rect(box, paint.darkened(0.42))
			draw_rect(Rect2(box.position, Vector2(wide, _cube - 6.0)), paint)
			draw_rect(Rect2(box.position, Vector2(wide, 5.0)), paint.lightened(0.28))
		else:
			# Il posto vuoto: un incavo nella carta.
			draw_rect(box, Color(WorkshopTheme.INK, 0.17))
			draw_rect(Rect2(box.position, Vector2(wide, 4.0)), Color(WorkshopTheme.INK, 0.24))
