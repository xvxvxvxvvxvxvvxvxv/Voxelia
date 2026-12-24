class_name KraftSlip
extends KraftSheet
## Un cartellino grande quanto quello che c'è scritto. Il testo lungo va a capo invece di uscire dal foglio.

var row := HBoxContainer.new()
var _box := MarginContainer.new()


## [param margins] è lo spazio intorno al testo: sinistra e destra, sopra e sotto.
func _init(margins: Vector2, color: Color = KraftSheet.KRAFT, with_hole: bool = false) -> void:
	super(color, with_hole)
	for side: StringName in [&"margin_left", &"margin_right"]:
		_box.add_theme_constant_override(side, roundi(margins.x))
	for side: StringName in [&"margin_top", &"margin_bottom"]:
		_box.add_theme_constant_override(side, roundi(margins.y))
	if with_hole:
		_box.add_theme_constant_override(&"margin_left", roundi(margins.x + 22.0))
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 12)
	add_child(_box)
	_box.add_child(row)
	_box.minimum_size_changed.connect(hug)


func _ready() -> void:
	hug()


## Prende la misura di quello che contiene.
func hug() -> void:
	var needed: Vector2 = _box.get_combined_minimum_size()
	_box.size = needed
	size = needed


## Una scritta già tradotta, larga al massimo [param widest] pixel.
static func written(text: String, variant: StringName, widest: float) -> Label:
	var node: Label = ArtInterface.label(text, variant)
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.theme_changed.connect(func() -> void: fold(node, widest))
	node.ready.connect(func() -> void: fold(node, widest))
	return node


## Va a capo solo se serve: un testo corto tiene il foglio corto.
static func fold(node: Label, widest: float) -> void:
	var wide: float = node.get_theme_font(&"font").get_multiline_string_size(node.text, HORIZONTAL_ALIGNMENT_LEFT, -1, node.get_theme_font_size(&"font_size")).x
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wide > widest else TextServer.AUTOWRAP_OFF
	node.custom_minimum_size.x = widest if wide > widest else 0.0
	node.update_minimum_size()
