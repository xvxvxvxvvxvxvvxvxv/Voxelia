@abstract
class_name ArtInterface
extends CanvasLayer
## L'interfaccia di una direzione: HUD e zaino. Qui sta quello che è uguale per tutte: che cosa è scelto, i filtri, i tasti,
## le azioni sugli oggetti. Com'è fatta, lo decide ogni direzione.

const SKILLS: Array[StringName] = [&"attack", &"lunge", &"dodge", &"potion"]
## Il tipo mostrato da ogni linguetta, il suo testo e il suo segno.
const FILTERS: Array[Array] = [
	[&"", "bag.filter.all", &"all"], [&"w", "bag.filter.weapons", &"attack"], [&"h", "bag.filter.helmets", &"helmet"],
	[&"c", "bag.filter.armors", &"armor"], [&"s", "bag.filter.shields", &"shield"],
]
const SLOT_NAMES: Dictionary[StringName, String] = {&"w": "Arma", &"h": "Elmo", &"c": "Corazza", &"s": "Scudo"}
const SLOT_ICONS: Dictionary[StringName, StringName] = {&"w": &"attack", &"h": &"helmet", &"c": &"armor", &"s": &"shield"}
const ORDERS: PackedStringArray = ["Più recenti", "Rarità", "Potenza", "Valore", "Tipo"]

var hero: HeroSheet
var stage: ArtStage
var bag_open: bool = false
var filter: StringName = &""
var order := Backpack.Order.NEWEST
var selected: GearItem
var root := Control.new()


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


func toggle_bag() -> void:
	bag_open = not bag_open
	_show_bag(bag_open, false)
	if bag_open:
		choose(most_useful())


## L'oggetto da cui conviene cominciare: il più prezioso fra quelli che migliorano l'eroe.
func most_useful() -> GearItem:
	var list: Array[GearItem] = hero.backpack.shown(&"", Backpack.Order.VALUE)
	for item: GearItem in list:
		if hero.backpack.gain(item) > 0:
			return item
	return list[0] if not list.is_empty() else null


func choose(item: GearItem) -> void:
	selected = item
	_refresh_bag()


func set_filter(slot: StringName) -> void:
	filter = slot
	var list: Array[GearItem] = shown_items()
	if selected not in list:
		selected = list[0] if not list.is_empty() else null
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


func _on_backpack_changed() -> void:
	_refresh_hud()
	_refresh_bag()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inventory") or (bag_open and event.is_action_pressed(&"ui_cancel")):
		toggle_bag()
		get_viewport().set_input_as_handled()
	elif bag_open and (event.is_action_pressed(&"tab_next") or event.is_action_pressed(&"tab_previous")):
		var here: int = FILTERS.find_custom(func(entry: Array) -> bool: return entry[0] == filter)
		var step: int = 1 if event.is_action_pressed(&"tab_next") else -1
		set_filter(FILTERS[posmod(here + step, FILTERS.size())][0] as StringName)
		get_viewport().set_input_as_handled()


## Le differenze con quello che si indossa: [chiave del numero, valore dell'oggetto, differenza, unità].
func comparison(item: GearItem) -> Array[Array]:
	var current: GearItem = hero.backpack.worn.get(item.slot)
	var same: bool = current == item
	var rows: Array[Array] = [["Attacco" if item.slot == GearItem.WEAPON else "Difesa", item.power(), 0 if same else hero.backpack.gain(item), ""]]
	var critical: int = 0 if same or current == null else current.critical
	var life: int = 0 if same or current == null else current.life
	if item.critical > 0 or critical > 0:
		rows.append(["Critico", item.critical, 0 if same else item.critical - critical, "%"])
	if item.life > 0 or life > 0:
		rows.append(["Vita", item.life, 0 if same else item.life - life, ""])
	return rows


## I numeri dell'eroe: [testo, segno, valore].
func numbers() -> Array[Array]:
	return [["Attacco", &"attack", str(hero.attack())], ["Difesa", &"shield", str(hero.defense())],
		["Critico", &"target", "%d%%" % hero.critical()], ["Vita", &"heart", str(hero.life_max())]]


## Il capitolo e la cosa da fare, tradotti a pezzi come nell'originale.
func objective() -> PackedStringArray:
	var parts: PackedStringArray = hero.objective.split(" · ", true, 1)
	return PackedStringArray([tr(parts[0]) if parts.size() > 1 else "", tr(parts[-1])])


func clock() -> String:
	return "%d:%02d" % [hero.minutes / 60, hero.minutes % 60]


# ---------------------------------------------------------------- mattoncini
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


static func place(node: Control, box: Rect2) -> void:
	node.position = box.position
	node.size = box.size


## Un colore di testo diverso, senza toccare la misura (quella è del tema).
static func inked(node: Label, color: Color) -> Label:
	node.add_theme_color_override(&"font_color", color)
	return node
