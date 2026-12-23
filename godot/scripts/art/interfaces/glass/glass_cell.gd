class_name GlassCell
extends Button
## Un petalo del rosone. Il vetro lo disegna lo shader; qui ci sono l'oggetto e i suoi segni.

const TONES: PackedStringArray = ["cfd6e6", "3f9bff", "b45cff", "ffb02e", "ff4a4a"]

static var _lock: Texture2D = Pictogram.texture(&"lock", Color("f6efdc"), Color("6b5a2a"))

var item: GearItem
var gain: int = 0
var _picture := TextureRect.new()


func _init(side: float) -> void:
	flat = true
	size = Vector2.ONE * side
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for style: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled", &"hover_pressed"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_picture.position = Vector2.ONE * side * 0.08
	_picture.size = Vector2.ONE * side * 0.84
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.show_behind_parent = true
	add_child(_picture)


func show_item(new_item: GearItem, new_gain: int, picture: Texture2D) -> void:
	item = new_item
	gain = new_gain
	_picture.texture = picture
	tooltip_text = item.title() if item != null else ""
	focus_mode = Control.FOCUS_ALL if item != null else Control.FOCUS_NONE
	queue_redraw()


## Il petalo è tondo: gli angoli del quadrato appartengono ai vicini.
func _has_point(point: Vector2) -> bool:
	return point.distance_to(size * 0.5) < size.x * 0.54


func _draw() -> void:
	if item == null:
		return
	var at := Vector2(size.x * 0.13, size.y * 0.16)
	draw_colored_polygon(Rarity.shape(item.rarity, at, 11.5), Color(0.02, 0.02, 0.05, 0.9))
	draw_colored_polygon(Rarity.shape(item.rarity, at, 8.5), Color(TONES[item.rarity]))
	if gain > 0:
		var spot: Vector2 = size - Vector2(size.x * 0.14, size.y * 0.18)
		TrendMark.draw_on(self, spot, 13.0, gain, Color(0.02, 0.03, 0.05, 0.9))
		TrendMark.draw_on(self, spot, 10.0, gain, Color("8dff7a"))
	if item.locked:
		draw_texture_rect(_lock, Rect2(size.x * 0.02, size.y * 0.72, 28.0, 28.0), false)
