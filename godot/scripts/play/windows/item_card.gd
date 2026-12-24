class_name ItemCard
extends KraftSheet
## Il foglio che descrive la cosa scelta su un banco: nome, tipo, confronto con quello che si indossa, una nota, il prezzo e i comandi.
## Cresce verso l'alto con quello che c'è scritto. I comandi restano gli stessi mentre il resto si rifà: così il focus non si perde.

const MARGIN := Vector2(30.0, 20.0)
const RARITY_INKS: PackedStringArray = ["6b5a48", "1f5f93", "6f3a9c", "b5661a", "a52a35"]
const ACTIONS_WIDE: float = 226.0

var actions := VBoxContainer.new()
var _floor: float
var _low: float
var _row := HBoxContainer.new()
var _words := VBoxContainer.new()
var _facts := GridContainer.new()
var _is_below: bool = false
var _price := HBoxContainer.new()


## [param box] è il posto quando c'è scritto poco: il bordo di sotto resta fermo.
func _init(box: Rect2) -> void:
	super()
	mouse_filter = Control.MOUSE_FILTER_STOP
	_floor = box.end.y
	_low = box.size.y
	ArtInterface.place(self, box)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override(&"separation", 24)
	_row.position = MARGIN
	add_child(_row)
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_words.add_theme_constant_override(&"separation", 5)
	_row.add_child(_words)
	_facts.columns = 4
	_facts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_facts.add_theme_constant_override(&"h_separation", 14)
	_facts.add_theme_constant_override(&"v_separation", 4)
	_row.add_child(_facts)
	actions.custom_minimum_size.x = ACTIONS_WIDE
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override(&"separation", 12)
	_price.alignment = BoxContainer.ALIGNMENT_CENTER
	_price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actions.add_child(_price)
	_row.add_child(actions)
	_row.minimum_size_changed.connect(_arrange, CONNECT_DEFERRED)
	_words.minimum_size_changed.connect(_arrange, CONNECT_DEFERRED)


func add_action(variant: StringName, on_press: Callable) -> Button:
	var button := Button.new()
	button.theme_type_variation = variant
	button.pressed.connect(on_press)
	actions.add_child(button)
	return button


## Toglie le scritte: poi si aggiungono con i metodi qui sotto.
func wipe() -> void:
	_place_facts(false)
	for box: Container in [_words, _facts, _price]:
		ArtInterface.empty(box)
	_facts.columns = 4
	_facts.visible = false
	_price.visible = false


func add_title(text: String) -> void:
	_words.add_child(_line(text, &"Heading"))


func add_kind(item: GearItem) -> void:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 9)
	var mark := Control.new()
	mark.custom_minimum_size = Vector2(22.0, 22.0)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.draw.connect(func() -> void: mark.draw_colored_polygon(Rarity.shape(item.rarity, Vector2(11.0, 11.0), 10.0), Color(RARITY_INKS[item.rarity])))
	line.add_child(mark)
	line.add_child(ArtInterface.label("%s, %s" % [tr(Rarity.NAMES[item.rarity]), tr(ArtInterface.SLOT_NAMES[item.slot]).to_lower()], &"Ink"))
	_words.add_child(line)


## Una nota; con [param tone] in un colore, con [param sign] un segno davanti.
func add_note(text: String, tone: Color = WorkshopTheme.SOFT_INK, sign: StringName = &"") -> void:
	var note: Label = ArtInterface.inked(_line(text, &"Small"), tone)
	if sign.is_empty():
		_words.add_child(note)
		return
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 9)
	line.add_child(InkSign.new(sign, 26.0, tone, tone.lightened(0.35)))
	line.add_child(note)
	_words.add_child(line)


## Il confronto con quello che si indossa: numero, freccia, differenza.
func add_comparison(item: GearItem, pack: Backpack) -> void:
	_facts.visible = true
	for row: Array in pack.comparison(item):
		var gap: int = row[2]
		var tone: Color = WorkshopInterface.GOOD if gap > 0 else WorkshopInterface.BAD
		_facts.add_child(ArtInterface.label(row[0] as String, &"Ink"))
		_facts.add_child(ArtInterface.label("%d%s" % [row[1], row[3]], &"InkStrong"))
		_facts.add_child(TrendMark.new(gap, tone))
		_facts.add_child(ArtInterface.inked(ArtInterface.label("%d%s" % [absi(gap), row[3]] if gap != 0 else "", &"InkStrong"), tone))


## Prima e dopo: due numeri con una freccia in mezzo. Se sono uguali se ne scrive uno.
func add_step(name_key: String, before: int, after: int) -> void:
	_facts.visible = true
	_facts.add_child(ArtInterface.label(name_key, &"Ink"))
	_facts.add_child(ArtInterface.label(str(before), &"InkStrong"))
	_facts.add_child(ArtInterface.label("→" if after != before else "", &"Ink"))
	_facts.add_child(ArtInterface.inked(ArtInterface.label(str(after) if after != before else "", &"InkStrong"), WorkshopInterface.GOOD))


func set_price(amount: int, is_enough: bool) -> void:
	_price.visible = true
	_price.add_child(PriceMark.new(amount, is_enough, &"PriceBig", 38.0))


static func _line(text: String, variant: StringName) -> Label:
	var node: Label = ArtInterface.label(text, variant)
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


## I numeri stanno accanto al nome; se con le scritte grandi non c'è posto vanno sotto.
func _place_facts(is_below: bool) -> void:
	if _is_below == is_below:
		return
	_is_below = is_below
	_facts.reparent(_words if is_below else _row, false)
	# Sotto, due numeri per riga: la scheda resta bassa.
	_facts.columns = 8 if is_below else 4
	if is_below and _facts.get_combined_minimum_size().x > size.x - MARGIN.x * 2.0 - 24.0 - actions.get_combined_minimum_size().x:
		_facts.columns = 4
	if not is_below:
		_row.move_child(_facts, 1)


func _arrange() -> void:
	var wide: float = size.x - MARGIN.x * 2.0
	_place_facts(_words.get_combined_minimum_size().x + _facts.get_combined_minimum_size().x + actions.get_combined_minimum_size().x + 48.0 > wide)
	_row.size = Vector2(wide, 0.0)
	var tall: float = maxf(_low, _row.get_combined_minimum_size().y + MARGIN.y * 2.0 + 6.0)
	_row.size = Vector2(wide, tall - MARGIN.y * 2.0 - 6.0)
	position.y = _floor - tall
	size.y = tall
