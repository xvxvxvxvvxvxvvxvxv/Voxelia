class_name WorkshopWell
extends Button
## Una vaschetta del vassoio: l'oggetto è nel 3D sotto, qui ci sono i segni e la matita rossa che cerchia quello scelto.

const PENCIL := Color("d8412f")
const TONES: PackedStringArray = ["e8e2d2", "6fb7e8", "c08ae6", "f2b640", "ef6a5a"]

static var _lock: Texture2D = Pictogram.texture(&"lock", Color("f3eee2"), Color("5b4636"))

var item: GearItem
var gain: int = 0
var chosen: bool = false


func _init() -> void:
	flat = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	focus_mode = Control.FOCUS_ALL
	for style: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled", &"hover_pressed"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func show_item(new_item: GearItem, new_gain: int, is_chosen: bool) -> void:
	item = new_item
	gain = new_gain
	chosen = is_chosen
	tooltip_text = item.title() if item != null else ""
	queue_redraw()


func _draw() -> void:
	if item != null:
		var mark: PackedVector2Array = Rarity.shape(item.rarity, Vector2(17.0, 17.0), 9.0)
		draw_colored_polygon(Rarity.shape(item.rarity, Vector2(17.0, 18.5), 10.5), Color(0.05, 0.08, 0.06, 0.8))
		draw_colored_polygon(mark, Color(TONES[item.rarity]))
		if gain > 0:
			var at: Vector2 = size - Vector2(18.0, 17.0)
			TrendMark.draw_on(self, at + Vector2(0.0, 1.0), 13.0, gain, Color(0.04, 0.09, 0.05, 0.85))
			TrendMark.draw_on(self, at, 10.0, gain, Color("9fdc6b"))
		if item.locked:
			draw_texture_rect(_lock, Rect2(5.0, size.y - 34.0, 32.0, 32.0), false)
	if item != null and is_hovered() and not chosen:
		_draw_pencil(1, 0.55)
	if chosen or has_focus():
		_draw_pencil(3 if has_focus() else 2, 1.0)


## Un cerchio fatto a mano, in più giri che non combaciano.
func _draw_pencil(laps: int, strength: float) -> void:
	var center: Vector2 = size * 0.5
	var radius: Vector2 = size * 0.5 + Vector2(5.0, 5.0)
	for lap: int in laps:
		var line: PackedVector2Array = []
		for i: int in 65:
			var angle: float = TAU * i / 60.0 + lap * 1.7
			var wobble: float = 1.0 + 0.022 * sin(angle * 3.0 + lap * 2.1) + 0.014 * sin(angle * 5.0 + lap)
			# Un quadrato arrotondato: cerchia la vaschetta senza coprire quelle accanto.
			var ray := Vector2(cos(angle), sin(angle))
			var reach: float = pow(pow(absf(ray.x), 5.0) + pow(absf(ray.y), 5.0), -0.2)
			line.append(center + ray * reach * radius * wobble)
		draw_polyline(line, Color(PENCIL, strength * (1.0 if lap == 0 else 0.8)), 4.0 - lap * 0.6, true)
