class_name WovenPatch
extends Button
## Una toppa che si può scegliere: casella, linguetta, scudo o bottone. Il testo è del bottone, la stoffa la tesse il telaio.

signal changed

enum Shape { CELL, TAB, SHIELD, BUTTON }

var shape := Shape.CELL
var box: Rect2 ## in punti
var item: GearItem
var gain: int = 0
var picture: Texture2D
var sign: Texture2D
var ground := Stitch.NIGHT
var chosen: bool = false


func _init(kind: Shape, at: Rect2, tone: Color = Stitch.NIGHT) -> void:
	shape = kind
	box = at
	ground = tone
	ArtInterface.place(self, Rect2(at.position * Stitch.SIDE, at.size * Stitch.SIDE))
	for style: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled", &"hover_pressed"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	for happening: Signal in [focus_entered, focus_exited, mouse_entered, mouse_exited, button_down, button_up]:
		happening.connect(changed.emit)


func show_item(new_item: GearItem, new_gain: int, shot: Texture2D) -> void:
	item = new_item
	gain = new_gain
	picture = shot
	tooltip_text = item.title() if item != null else ""
	focus_mode = Control.FOCUS_ALL if item != null else Control.FOCUS_NONE


func weave(canvas: CanvasItem) -> void:
	var tone: Color = ground
	if item != null:
		tone = Color(Stitch.RARITY[item.rarity]).darkened(0.55)
	if is_hovered() and focus_mode != Control.FOCUS_NONE:
		tone = tone.lightened(0.12)
	var trim: Color = Color(Stitch.RARITY[item.rarity]) if item != null else (Stitch.GOLD if chosen else Stitch.CORD)
	if shape == Shape.SHIELD:
		Stitch.shield(canvas, box, tone, trim)
	elif shape == Shape.CELL and item == null:
		_empty(canvas)
	else:
		Stitch.patch(canvas, box, tone, trim)
	if sign != null:
		var middle: Vector2 = (box.get_center() - Vector2(8.0, 8.0 if shape != Shape.SHIELD else 10.0)).floor()
		canvas.draw_texture_rect(sign, Rect2(middle, Vector2(16.0, 16.0)), false)
	if picture != null:
		var side: float = picture.get_width()
		var spot: Vector2 = (box.get_center() - Vector2.ONE * side * 0.5).floor() - Vector2(0.0, 5.0 if shape == Shape.SHIELD else 0.0)
		Stitch.outlined(canvas, picture, Rect2(spot, Vector2.ONE * side))
	if item != null:
		_marks(canvas)
	if has_focus() or (chosen and shape == Shape.CELL):
		_focus(canvas, has_focus())


## Un posto vuoto è solo imbastito: quattro angoli di filo sul fondo del telo.
func _empty(canvas: CanvasItem) -> void:
	canvas.draw_rect(box, Color(Stitch.INK, 0.42))
	for x: int in range(2, int(box.size.x) - 2, 4):
		for y: float in [1.0, box.size.y - 2.0]:
			canvas.draw_rect(Rect2(box.position + Vector2(x, y), Vector2(2.0, 1.0)), Color(Stitch.CORD, 0.55))
	for y: int in range(2, int(box.size.y) - 2, 4):
		for x: float in [1.0, box.size.x - 2.0]:
			canvas.draw_rect(Rect2(box.position + Vector2(x, y), Vector2(1.0, 2.0)), Color(Stitch.CORD, 0.55))


func _marks(canvas: CanvasItem) -> void:
	var small := Vector2(7.0, 7.0)
	var mark: Texture2D = Stitch.motif(StringName("rarity%d" % item.rarity))
	var corner: Vector2 = box.position + (Vector2(3.0, 3.0) if shape == Shape.CELL else Vector2((box.size.x - 7.0) * 0.5, box.size.y - 16.0))
	Stitch.outlined(canvas, mark, Rect2(corner.floor(), small), Color(Stitch.RARITY[item.rarity]).lightened(0.15))
	if shape != Shape.CELL:
		return
	if gain > 0:
		Stitch.outlined(canvas, Stitch.motif(&"better"), Rect2(box.end - Vector2(10.0, 10.0), small), Color("b6d063"))
	if item.locked:
		Stitch.outlined(canvas, Stitch.motif(&"lock"), Rect2(box.position + Vector2(3.0, box.size.y - 10.0), small), Stitch.LINEN)


## Chi ha il focus è cucito in oro: cornice doppia e quattro nappe agli angoli.
func _focus(canvas: CanvasItem, strong: bool) -> void:
	var tone: Color = Color("ffd76a") if strong else Stitch.LINEN
	var frame: Rect2 = box.grow(2.0)
	canvas.draw_rect(frame.grow(1.0), Stitch.INK, false, 1.0)
	for ring: int in 2:
		var edge: Rect2 = frame.grow(-ring)
		for side: Rect2 in [Rect2(edge.position, Vector2(edge.size.x, 1.0)), Rect2(edge.position.x, edge.end.y - 1.0, edge.size.x, 1.0),
				Rect2(edge.position, Vector2(1.0, edge.size.y)), Rect2(edge.end.x - 1.0, edge.position.y, 1.0, edge.size.y)]:
			canvas.draw_rect(side, tone)
	if strong:
		for corner: Vector2 in [frame.position, Vector2(frame.end.x, frame.position.y), frame.end, Vector2(frame.position.x, frame.end.y)]:
			canvas.draw_rect(Rect2(corner - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), Stitch.INK)
			canvas.draw_rect(Rect2(corner - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), Stitch.RED)
