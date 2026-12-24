class_name GoodsWell
extends Button
## Una vaschetta di un vassoio: l'oggetto è nel 3D sotto; qui ci sono i segni, il cartellino del prezzo e la matita rossa di quella scelta.

const TAG := Color("ecd9b0")
const DEAL := Color("f0b83c")

var good: Good
## Lo spazio della vaschetta, senza il ripiano del cartellino.
var hollow := Vector2.ZERO:
	set(value):
		hollow = value
		_marks.size = value
		_fit()
## È quella scelta: resta cerchiata anche quando il focus è sui bottoni della scheda.
var is_picked: bool = false:
	set(value):
		is_picked = value
		_mark()
var _marks := WorkshopWell.new()
var _tag: KraftSheet
## Va tenuto: disegnando, il motore usa la trama dopo che la funzione è finita.
var _sign: Texture2D
var _stamp: PanelContainer
var _count: Label


func _init() -> void:
	flat = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	focus_mode = Control.FOCUS_ALL
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	for style: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled", &"hover_pressed"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	_marks.focus_mode = Control.FOCUS_NONE
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_marks)
	for change: Signal in [focus_entered, focus_exited, mouse_entered, mouse_exited]:
		change.connect(_mark)


func show_good(new_good: Good) -> void:
	good = new_good
	_sign = Pictogram.texture(good.sign, Color("16301f"), Color("16301f")) if good != null and not good.sign.is_empty() else null
	focus_mode = Control.FOCUS_ALL if good != null else Control.FOCUS_NONE
	for old: Control in [_tag, _stamp, _count]:
		if old != null:
			old.queue_free()
	_tag = null
	_stamp = null
	_count = null
	if good != null:
		if good.is_sold:
			_add_stamp()
		elif good.price >= 0:
			_add_tag()
		if good.count > 1:
			_count = ArtInterface.label("×%d" % good.count, &"Number")
			_count.add_theme_color_override(&"font_shadow_color", Color(0.04, 0.09, 0.05, 0.95))
			_count.add_theme_constant_override(&"shadow_outline_size", 9)
			add_child(_count)
			_count.minimum_size_changed.connect(_fit)
	_fit()
	_mark()
	queue_redraw()


func _add_tag() -> void:
	_tag = KraftSheet.new(TAG if not good.is_deal else Color("f3c95a"))
	add_child(_tag)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 3)
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tag.add_child(row)
	if good.change != 0:
		row.add_child(TrendMark.new(good.change, good.change_tone(), 17.0))
	row.add_child(PriceMark.new(good.price, good.is_enough, &"PriceText", 25.0))
	row.minimum_size_changed.connect(_fit)


func _add_stamp() -> void:
	_stamp = PanelContainer.new()
	_stamp.theme_type_variation = &"SoldStamp"
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.add_child(ArtInterface.label("Venduto", &"SoldText"))
	add_child(_stamp)
	_stamp.minimum_size_changed.connect(_fit)


func _fit() -> void:
	if _tag != null:
		var wide: float = minf(maxf((_tag.get_child(-1) as Control).get_combined_minimum_size().x + 22.0, 84.0), size.x + 8.0)
		var high: float = maxf(34.0, (_tag.get_child(-1) as Control).get_combined_minimum_size().y + 4.0)
		ArtInterface.place(_tag, Rect2((size.x - wide) * 0.5, hollow.y + (size.y - hollow.y - high) * 0.5 + 3.0, wide, high))
		_tag.pivot_offset = _tag.size * 0.5
		_tag.rotation = deg_to_rad(1.6 * sin(position.x * 0.7 + position.y))
	if _stamp != null:
		_stamp.size = Vector2.ZERO
		_stamp.pivot_offset = _stamp.size * 0.5
		_stamp.position = (hollow - _stamp.size) * 0.5
		_stamp.rotation = deg_to_rad(-14.0)
		_stamp.scale = Vector2.ONE * minf(1.0, hollow.x * 1.04 / maxf(1.0, _stamp.size.x))
	if _count != null:
		_count.position = hollow - _count.get_combined_minimum_size() - Vector2(9.0, 2.0)


func _mark() -> void:
	_marks.show_item(good.item if good != null and not good.is_sold else null, good.gain if good != null else 0, is_hovered() or has_focus() or (is_picked and good != null))
	queue_redraw()


## Un posto vuoto mostra il segno di che cosa ci andrebbe; l'affare del giorno ha un bollino senape in un angolo.
func _draw() -> void:
	if good != null and not good.sign.is_empty():
		var side: float = roundf(hollow.x * 0.42 / 16.0) * 16.0
		draw_texture_rect(_sign, Rect2((hollow - Vector2.ONE * side) * 0.5, Vector2.ONE * side), false, Color(1.0, 1.0, 1.0, 0.5))
	if good == null or not good.is_deal or good.is_sold:
		return
	var at := Vector2(hollow.x - 17.0, 17.0)
	var points: PackedVector2Array = []
	for i: int in 24:
		points.append(at + Vector2.from_angle(TAU * i / 24.0) * (17.0 if i % 2 == 0 else 13.0))
	draw_colored_polygon(Transform2D(0.0, Vector2(1.0, 3.0)) * points, Color(0.05, 0.08, 0.06, 0.7))
	draw_colored_polygon(points, DEAL)
	draw_colored_polygon(Rarity.shape(3, at, 7.5), WorkshopTheme.INK)
