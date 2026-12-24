@abstract
class_name ArtInterface
extends CanvasLayer
## L'interfaccia di una direzione: HUD e zaino. Qui sta quello che è uguale per tutte: che cosa è scelto, i filtri, i tasti,
## le azioni sugli oggetti. Com'è fatta, lo decide ogni direzione.

## Lo zaino si è aperto o chiuso.
signal bag_toggled(open: bool)

## La misura su cui sono disegnate le interfacce. La finestra può essere più larga o più alta, mai più piccola.
const DESIGN := Vector2(1920.0, 1080.0)
const SKILLS: Array[StringName] = [&"attack", &"lunge", &"dodge", &"potion"]
## Il tipo mostrato da ogni linguetta, il suo testo e il suo segno.
const FILTERS: Array[Array] = [
	[&"", "bag.filter.all", &"all"], [&"w", "bag.filter.weapons", &"attack"], [&"h", "bag.filter.helmets", &"helmet"],
	[&"c", "bag.filter.armors", &"armor"], [&"s", "bag.filter.shields", &"shield"],
]
const SLOT_NAMES: Dictionary[StringName, String] = {&"w": "Arma", &"h": "Elmo", &"c": "Corazza", &"s": "Scudo"}
const SLOT_ICONS: Dictionary[StringName, StringName] = {&"w": &"attack", &"h": &"helmet", &"c": &"armor", &"s": &"shield"}
const MOVES: Array[StringName] = [&"ui_left", &"ui_right", &"ui_up", &"ui_down"]
const ORDERS: PackedStringArray = ["Più recenti", "Rarità", "Potenza", "Valore", "Tipo"]

var hero: HeroSheet
var stage: ArtStage
var bag_open: bool = false
## Vero mentre c'è una finestra davanti: lo zaino non le si apre sopra.
var is_covered: bool = false
var filter: StringName = &""
var order := Backpack.Order.NEWEST
var selected: GearItem
var root := Control.new()
## I due comandi dell'oggetto scelto. Restano gli stessi mentre la scheda attorno si rifà, e cambiano solo scritta:
## così premerli non li fa sparire sotto le dita.
var wear_button: Button
var lock_button: Button
var drop_button: Button
var destroy_button: Button
## Chi mette a terra quello che si getta. Senza, il comando non c'è.
var throw_down: Callable
## Vero dopo il primo tocco su «Distruggi»: il secondo lo fa davvero.
var is_destroying: bool = false:
	set(value):
		is_destroying = value
		_name_actions()
## Il posto di quello scelto nell'elenco: se sparisce, si passa al vicino.
var _place: int = 0
## Dove va il focus quando resta senza posto: la casella dell'oggetto scelto o, se non si vede, la linguetta accesa.
var _home: Control


func _init(sheet: HeroSheet, on_stage: ArtStage) -> void:
	hero = sheet
	stage = on_stage


func _ready() -> void:
	add_child(InputDevice.new())
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = ThemeScaler.scaled(look(), Settings.current.text_scale)
	add_child(root)
	_build_hud()
	_build_bag()
	hero.backpack.changed.connect(_on_backpack_changed)
	_show_bag(bag_open, true)
	if bag_open:
		choose(most_useful())
	_refresh_hud()


## Il tema: font, colori, stili. È uno solo per tutta l'interfaccia.
@abstract func look() -> Theme


@abstract func _build_hud() -> void


@abstract func _build_bag() -> void


@abstract func _refresh_hud() -> void


## Rimette a posto lo zaino dopo ogni cambio: oggetti, linguette, scheda.
@abstract func _refresh_bag() -> void


## Apre o chiude; [param at_once] senza animazione.
@abstract func _show_bag(open: bool, at_once: bool) -> void


## Da chiamare quando cambiano vita, fatica, pozioni o livello.
func refresh_hud() -> void:
	_refresh_hud()


func toggle_bag() -> void:
	bag_open = not bag_open
	bag_toggled.emit(bag_open)
	_show_bag(bag_open, false)
	if bag_open:
		choose(most_useful())
	else:
		get_viewport().gui_release_focus()


## L'oggetto da cui conviene cominciare: il più prezioso fra quelli che migliorano l'eroe.
func most_useful() -> GearItem:
	var list: Array[GearItem] = hero.backpack.shown(&"", Backpack.Order.VALUE)
	for item: GearItem in list:
		if hero.backpack.gain(item) > 0:
			return item
	return list[0] if not list.is_empty() else null


func choose(item: GearItem) -> void:
	selected = item
	is_destroying = false
	_refresh_bag()


func set_filter(slot: StringName) -> void:
	filter = slot
	var list: Array[GearItem] = shown_items()
	if selected not in list:
		selected = list[0] if not list.is_empty() else null
	is_destroying = false
	_refresh_bag()


func next_order() -> void:
	order = ((order + 1) % ORDERS.size()) as Backpack.Order
	_refresh_bag()


func shown_items() -> Array[GearItem]:
	return hero.backpack.shown(filter, order)


func is_worn(item: GearItem) -> bool:
	return item != null and hero.backpack.worn.get(item.slot) == item


func wear_selected() -> void:
	if selected == null:
		return
	if is_worn(selected):
		hero.backpack.take_off(selected.slot)
	else:
		hero.backpack.wear(selected)


func wear_best() -> void:
	hero.backpack.wear_best()


func toggle_lock() -> void:
	if selected != null:
		hero.backpack.toggle_lock(selected)


func drop_selected() -> void:
	if selected != null and throw_down.is_valid():
		throw_down.call(selected)


## La prima volta chiede soltanto: quello che si distrugge non torna.
func destroy_selected() -> void:
	if selected == null:
		return
	if is_destroying:
		hero.backpack.destroy(selected)
	else:
		is_destroying = true


func _name_actions() -> void:
	wear_button.visible = selected != null and not (is_worn(selected) and Backpack.is_basic(selected))
	lock_button.visible = selected != null
	var is_inside: bool = selected != null and not is_worn(selected)
	drop_button.visible = is_inside and throw_down.is_valid() and not is_destroying
	destroy_button.visible = is_inside
	if selected != null:
		wear_button.text = "Togli" if is_worn(selected) else "Equipaggia"
		lock_button.text = "bag.unlock" if selected.locked else "bag.lock"
		drop_button.disabled = selected.locked or selected.arena
		destroy_button.disabled = selected.locked
		var why: String = "bag.unlock_first" if selected.locked else ""
		drop_button.tooltip_text = "bag.drop.arena" if selected.arena else (why if why else "bag.drop.help")
		destroy_button.tooltip_text = why if why else "bag.destroy.help"


## Da chiamare dopo ogni cambio. Il focus resta sul comando che si sta usando; va sull'oggetto scelto [param cell] se si
## stavano scorrendo gli oggetti, o se quello che l'aveva non c'è più.
func _keep_focus(cell: Control, tab: Control, cells: Array) -> void:
	_home = cell if cell != null else tab
	var here: Control = get_viewport().gui_get_focus_owner()
	var on_a_cell: bool = cells.any(func(one: Control) -> bool: return one == here)
	if bag_open and (here == null or on_a_cell):
		_home.grab_focus()


func _on_backpack_changed() -> void:
	is_destroying = false
	if selected != null and not is_worn(selected) and selected not in hero.backpack.items:
		var list: Array[GearItem] = shown_items()
		selected = list[mini(_place, list.size() - 1)] if not list.is_empty() else null
	_refresh_hud()
	_refresh_bag()


func _unhandled_input(event: InputEvent) -> void:
	if is_covered:
		return
	if bag_open and MOVES.any(func(move: StringName) -> bool: return event.is_action(move)):
		# Sul controller la croce a sinistra apre lo zaino, ma dentro serve a muoversi: al bordo non deve richiuderlo.
		if event.is_pressed() and get_viewport().gui_get_focus_owner() == null:
			_home.grab_focus()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"inventory") or (bag_open and event.is_action_pressed(&"ui_cancel")):
		toggle_bag()
		get_viewport().set_input_as_handled()
	elif bag_open and (event.is_action_pressed(&"tab_next") or event.is_action_pressed(&"tab_previous")):
		var here: int = FILTERS.find_custom(func(entry: Array) -> bool: return entry[0] == filter)
		var step: int = 1 if event.is_action_pressed(&"tab_next") else -1
		set_filter(FILTERS[posmod(here + step, FILTERS.size())][0] as StringName)
		_home.grab_focus()
		get_viewport().set_input_as_handled()


## Le differenze con quello che si indossa: [chiave del numero, valore dell'oggetto, differenza, unità].
func comparison(item: GearItem) -> Array[Array]:
	return hero.backpack.comparison(item)


## I numeri dell'eroe: [testo, segno, valore].
func numbers() -> Array[Array]:
	return [["Attacco", &"attack", str(hero.attack())], ["Difesa", &"shield", str(hero.defense())],
		["Critico", &"target", "%d%%" % hero.critical()], ["Vita", &"heart", str(hero.life_max())]]


func clock() -> String:
	return "%d:%02d" % [hero.minutes / 60, hero.minutes % 60]


# ---------------------------------------------------------------- mattoncini
static func empty(node: Node) -> void:
	for child: Node in node.get_children():
		child.free()


static func label(text: String, variant: StringName = &"") -> Label:
	var node := Label.new()
	node.text = text
	node.theme_type_variation = variant
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


## Un titolo con accanto un numero, sulla stessa linea di base: il numero segue la lunghezza della parola in ogni lingua.
static func headline(title: Label, number: Label, gap: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", gap)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(title)
	var drop := MarginContainer.new()
	drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drop.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	drop.add_child(number)
	row.add_child(drop)
	row.ready.connect(func() -> void: drop.add_theme_constant_override(&"margin_top", roundi(_ascent(title) - _ascent(number))))
	return row


static func _ascent(node: Label) -> float:
	return node.get_theme_font(&"font").get_ascent(node.get_theme_font_size(&"font_size"))


## Fa di [param node] un foglio grande come il progetto, fermo a un punto della finestra: (0, 0) in alto a sinistra, (1, 1) in
## basso a destra, (0.5, 0.5) al centro. Dentro valgono le misure di progetto, qualunque proporzione abbia la finestra.
static func pin(node: Control, point: Vector2) -> Control:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for axis: int in 2:
		var first: Side = [SIDE_LEFT, SIDE_TOP][axis]
		var last: Side = [SIDE_RIGHT, SIDE_BOTTOM][axis]
		node.set_anchor_and_offset(first, point[axis], -DESIGN[axis] * point[axis], true)
		node.set_anchor_and_offset(last, point[axis], DESIGN[axis] * (1.0 - point[axis]))
	return node


static func place(node: Control, box: Rect2) -> void:
	node.position = box.position
	node.size = box.size


## Quanto rimpicciolire una scritta perché, andando a capo, stia in [param box]: 1 se ci sta così com'è. Il nodo dev'essere già nell'albero.
static func fitting(node: Label, box: Vector2, least: float = 0.5) -> float:
	var font: Font = node.get_theme_font(&"font")
	var high: int = node.get_theme_font_size(&"font_size")
	var words: String = node.atr(node.text)
	var longest: float = 0.0
	for word: String in words.split(" "):
		longest = maxf(longest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, high).x)
	var ratio: float = 1.0
	while ratio > least:
		var room: Vector2 = box / ratio
		var need: Vector2 = font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, room.x, high)
		var lines: int = roundi(need.y / font.get_height(high))
		if longest <= room.x and need.y + (lines - 1) * node.get_theme_constant(&"line_spacing") <= room.y:
			break
		ratio -= 0.05
	return maxf(ratio, least)


## Mette una scritta in un riquadro: va a capo e, se non basta, si rimpicciolisce.
static func fit(node: Label, box: Rect2) -> void:
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var ratio: float = fitting(node, box.size)
	node.scale = Vector2.ONE * ratio
	# Prima la larghezza: finché non la conosce, la scritta crede di aver bisogno di una riga per parola e non scende di altezza.
	node.update_minimum_size()
	node.size = Vector2(box.size.x / ratio, 0.0)
	node.update_minimum_size()
	place(node, Rect2(box.position, box.size / ratio))


## Rimpicciolisce un gruppo di pezzi finché sta in [param room].
static func squeeze(node: Control, room: Vector2) -> void:
	var need: Vector2 = node.get_combined_minimum_size()
	node.scale = Vector2.ONE * minf(1.0, minf(room.x / need.x, room.y / need.y))


## Un colore di testo diverso, senza toccare la misura (quella è del tema).
static func inked(node: Label, color: Color) -> Label:
	node.add_theme_color_override(&"font_color", color)
	return node
