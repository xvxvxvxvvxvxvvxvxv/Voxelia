@abstract
class_name StallWindow
extends GameWindow
## Davanti al banco di qualcuno: a sinistra il negoziante, dal vivo, con le notizie di oggi; a destra il suo banco di noce con la merce,
## la scheda di quella scelta e le monete che si hanno. Dietro si vede ancora la bottega.

const BENCH := Vector2(980.0, 1080.0)
## Di quanto spostare la telecamera (vedi [method CameraDirector.go_to]) perché quello che si guarda resti nella metà libera, sopra il foglio.
const ASIDE := Vector2(0.24, -0.12)
const FACE := Rect2(66.0, 556.0, 392.0, 480.0)
const SHEET_LEFT: float = 444.0
const SHEET_WIDE: float = 462.0
const FLOOR: float = 1036.0
const SHEET_LOW: float = 200.0
## Più grande di così il titolo finirebbe sopra le linguette.
const TITLE_MOST: int = 60
const CARD := Rect2(44.0, 762.0, 892.0, 212.0)

var journey: Journey
var hero: HeroSheet
var counter := GoodsCounter.new()
var card := ItemCard.new(CARD)
var foot := HBoxContainer.new()
var tabs := HBoxContainer.new()
var close_button := Button.new()
## La colonna del banco, alta come il progetto e ferma in mezzo.
var desk: Control
var portrait: Portrait
var _heading: String
var _keeper: String
var _model: String
var _panel := Control.new()
var _left: Control
var _sheet := KraftSheet.new()
var _news := VBoxContainer.new()
var _plate := PanelContainer.new()
var _gold: Label
var _title: Label
var _head := HBoxContainer.new()
var _key := InputGlyph.new(&"ui_cancel", 40.0)
var _day := ArtInterface.label("", &"Small")
var _said := ArtInterface.label("", &"InkStrong")
var _shown_gold: float = -1.0


## [param who] è il nome di chi tiene il banco e [param heading] il titolo: chiavi o frasi pronte. Senza [param model_name] niente ritratto.
func _init(whose: Journey, who: String, model_name: String, heading: String) -> void:
	super()
	journey = whose
	hero = whose.hero
	_keeper = who
	_model = model_name
	_heading = heading


func _ready() -> void:
	_build_keeper()
	_build_bench()
	_stock_up()
	for button: Control in card.actions.get_children() + foot.get_children():
		button.visibility_changed.connect(_link, CONNECT_DEFERRED)
	_refresh()
	_link()
	_make_room()
	foot.minimum_size_changed.connect(_make_room, CONNECT_DEFERRED)
	_slide_in()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()
	if (what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_THEME_CHANGED) and is_node_ready():
		_make_room.call_deferred()


## Mette i vassoi, le linguette e i comandi.
@abstract func _stock_up() -> void


## Riscrive tutto quello che può essere cambiato: merce, prezzi, scheda.
@abstract func _refresh() -> void


# ---------------------------------------------------------------- com'è fatta
func _build_keeper() -> void:
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = [Color(0.07, 0.04, 0.02, 0.0), Color(0.07, 0.04, 0.02, 0.66)]
	fade.fill_to = Vector2(0.0, 1.0)
	var dusk := TextureRect.new()
	dusk.texture = fade
	dusk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dusk.set_anchors_preset(Control.PRESET_FULL_RECT)
	dusk.anchor_top = 0.36
	add_child(dusk)
	_left = ArtInterface.pin(Control.new(), Vector2(0.0, 1.0))
	add_child(_left)
	_left.add_child(_sheet)
	_news.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_news.add_theme_constant_override(&"separation", 6)
	_sheet.add_child(_news)
	for line: Label in [_day, _said]:
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		line.custom_minimum_size.x = SHEET_WIDE - 78.0
	_news.add_child(_day)
	_news.add_child(_said)
	_news.minimum_size_changed.connect(_arrange_sheet, CONNECT_DEFERRED)
	if not _model.is_empty():
		portrait = Portrait.new()
		ArtInterface.place(portrait, FACE)
		portrait.rotation = deg_to_rad(-0.8)
		_left.add_child(portrait)
		portrait.show_model(_model, hash(_keeper))
	_plate.theme_type_variation = &"NamePlate"
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.rotation = deg_to_rad(-0.8)
	_plate.add_child(ArtInterface.label(_keeper, &"Heading"))
	_left.add_child(_plate)
	_plate.minimum_size_changed.connect(_arrange_sheet, CONNECT_DEFERRED)
	_arrange_sheet()


func _build_bench() -> void:
	_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_panel.offset_left = -BENCH.x
	add_child(_panel)
	var shade := TextureRect.new()
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = [Color(0.06, 0.03, 0.02, 0.0), Color(0.06, 0.03, 0.02, 0.6)]
	shade.texture = fade
	_panel.add_child(shade)
	WorkshopInterface._strip(shade, -46.0, 0.0)
	_panel.add_child(counter)
	WorkshopInterface._strip(counter, 0.0, BENCH.x)
	var lip := ColorRect.new()
	lip.color = Color("8a5f42")
	_panel.add_child(lip)
	WorkshopInterface._strip(lip, 0.0, 5.0)
	desk = Control.new()
	desk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desk.set_anchors_preset(Control.PRESET_CENTER)
	desk.offset_left = -BENCH.x * 0.5
	desk.offset_right = BENCH.x * 0.5
	desk.offset_top = -BENCH.y * 0.5
	desk.offset_bottom = BENCH.y * 0.5
	_panel.add_child(desk)
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ArtInterface.place(_head, Rect2(44.0, 16.0, 892.0, 76.0))
	_title = ArtInterface.label(_heading, &"Title")
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_head.add_child(_title)
	_gold = ArtInterface.label("", &"Title")
	_gold.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_head.add_child(_gold)
	_head.add_child(InkSign.new(&"coin", 48.0, Color("7a4d12"), Color("f0be4e")))
	desk.add_child(_head)
	tabs.add_theme_constant_override(&"separation", 10)
	ArtInterface.place(tabs, Rect2(44.0, 98.0, 892.0, 58.0))
	desk.add_child(tabs)
	desk.add_child(card)
	foot.add_theme_constant_override(&"separation", 14)
	ArtInterface.place(foot, Rect2(44.0, 994.0, 892.0, 60.0))
	desk.add_child(foot)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(gap)
	_key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(_key)
	close_button.theme_type_variation = &"Quiet"
	close_button.text = "Chiudi"
	close_button.pressed.connect(leave)
	foot.add_child(close_button)


func add_foot(variant: StringName, on_press: Callable) -> Button:
	var button := Button.new()
	button.theme_type_variation = variant
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.pressed.connect(on_press)
	foot.add_child(button)
	foot.move_child(button, foot.get_child_count() - 4)
	return button


## Un vassoio con l'angolo in [param corner], misurato sul banco di progetto; [param ratio] lo ingrandisce.
func add_tray(tray: GoodsTray, corner: Vector2, ratio: float = 1.0) -> GoodsTray:
	tray.chosen.connect(func(_good: Good) -> void: _link.call_deferred())
	return counter.add_tray(tray, corner - BENCH * 0.5, ratio)


## Dalla merce si scende alla scheda e poi ai comandi in fondo; risalendo si torna alla cosa scelta, non a quella più vicina.
func _link() -> void:
	if _is_leaving or not is_inside_tree():
		return
	var is_shown := func(node: Node) -> bool: return node is BaseButton and (node as BaseButton).visible
	var acts: Array = card.actions.get_children().filter(is_shown)
	var feet: Array = foot.get_children().filter(is_shown)
	var goods_well: Control
	for tray: GoodsTray in counter.trays:
		tray.exit_below = acts[0] if not acts.is_empty() else feet[0]
		if goods_well == null and tray.picked_well() != null:
			goods_well = tray.picked_well()
	for i: int in acts.size():
		var act: Control = acts[i]
		act.focus_neighbor_bottom = act.get_path_to(acts[i + 1] as Control if i + 1 < acts.size() else feet[0] as Control)
		act.focus_neighbor_top = act.get_path_to(acts[i - 1] as Control if i > 0 else goods_well) if i > 0 or goods_well != null else ^""
		act.focus_neighbor_left = act.get_path_to(goods_well) if goods_well != null else ^""
	var above: Control = acts.back() if not acts.is_empty() else goods_well
	for one: Control in feet:
		one.focus_neighbor_top = one.get_path_to(above) if above != null else ^""


## Con le scritte ingrandite il titolo cresce finché ci sta (è già il più grande di tutti), e il tasto per uscire lascia il posto ai comandi.
func _make_room() -> void:
	if _is_leaving or not is_inside_tree():
		return
	var free: float = _head.size.x - 48.0 - _head.get_theme_constant(&"separation") * 2.0 - 30.0
	var font: Font = _title.get_theme_font(&"font")
	for label: Label in [_title, _gold]:
		label.remove_theme_font_size_override(&"font_size")
	var letters: int = mini(TITLE_MOST, _title.get_theme_font_size(&"font_size"))
	while letters > 24 and font.get_string_size(_title.atr(_title.text) + _gold.text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x > free:
		letters -= 2
	for label: Label in [_title, _gold]:
		label.add_theme_font_size_override(&"font_size", letters)
	_key.show()
	_key.visible = foot.get_combined_minimum_size().x <= foot.size.x


## Il foglio delle notizie cresce verso l'alto, con la targhetta sopra.
func _arrange_sheet() -> void:
	_news.size = Vector2(SHEET_WIDE - 78.0, 0.0)
	var tall: float = maxf(SHEET_LOW, _news.get_combined_minimum_size().y + 76.0)
	ArtInterface.place(_sheet, Rect2(SHEET_LEFT, FLOOR - tall, SHEET_WIDE, tall))
	_news.position = Vector2(48.0, 40.0)
	_plate.size = Vector2.ZERO
	var name_size: Vector2 = _plate.get_combined_minimum_size()
	# Un nome lungo arretra sulla cornice del ritratto, invece di finire sotto il banco.
	_plate.position = Vector2(minf(SHEET_LEFT + 34.0, SHEET_LEFT + SHEET_WIDE - name_size.x), _sheet.position.y + 20.0 - name_size.y)


func _slide_in() -> void:
	var away: float = BENCH.x + 60.0
	_panel.offset_left = -BENCH.x + away
	_panel.offset_right = away
	_left.modulate.a = 0.0
	var move: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	move.tween_property(_panel, ^"offset_left", -BENCH.x, 0.38)
	move.tween_property(_panel, ^"offset_right", 0.0, 0.38)
	move.tween_property(_left, ^"modulate:a", 1.0, 0.2)


# ---------------------------------------------------------------- che cosa si legge
## Le notizie di oggi: la prima riga è il giorno, le altre [param lines]. Sotto resta l'ultima cosa detta.
func tell_news(lines: Array[String]) -> void:
	_tell_time()
	for old: Node in _news.get_children().slice(1, -1):
		old.free()
	for i: int in lines.size():
		var line: Label = ItemCard._line(lines[i], &"Ink")
		line.custom_minimum_size.x = SHEET_WIDE - 78.0
		_news.add_child(line)
		_news.move_child(line, 1 + i)


func _tell_time() -> void:
	_day.text = tr("shop.day").format([journey.clock.day(), journey.clock.text()])


## Che cosa è appena successo; [param is_bad] in rosso. Il negoziante accompagna con un gesto.
func say(text: String, is_bad: bool = false) -> void:
	_said.text = text
	_said.visible = not text.is_empty()
	ArtInterface.inked(_said, WorkshopInterface.BAD if is_bad else WorkshopInterface.GOOD)
	if portrait != null and not text.is_empty():
		portrait.talk(1.2)
	_said.pivot_offset = Vector2(0.0, 20.0)
	_said.scale = Vector2.ONE * 1.06
	create_tween().tween_property(_said, ^"scale", Vector2.ONE, 0.2)


## Le monete contano fino alla somma nuova: si vede che sono scese o salite.
func _process(delta: float) -> void:
	_tell_time()
	if _shown_gold != hero.gold:
		var is_first: bool = _shown_gold < 0.0
		var goal: float = hero.gold
		_shown_gold = goal if is_first or absf(_shown_gold - goal) < 1.0 else lerpf(_shown_gold, goal, 1.0 - exp(-14.0 * delta))
		_gold.text = PriceMark.grouped(roundi(_shown_gold))


## Il tasto per usare le cose vale come conferma, come nei dialoghi.
func _unhandled_input(event: InputEvent) -> void:
	super(event)
	var here := get_viewport().gui_get_focus_owner() as BaseButton if is_inside_tree() else null
	if not _is_leaving and event.is_action_pressed(&"interact") and here != null and is_ancestor_of(here):
		get_viewport().set_input_as_handled()
		here.pressed.emit()
	elif not _is_leaving and here == null and ArtInterface.MOVES.any(func(move: StringName) -> bool: return event.is_action_pressed(move)):
		get_viewport().set_input_as_handled()
		_take_focus()


## Dove va il focus quando non ce l'ha nessuno.
func _take_focus() -> void:
	for tray: GoodsTray in counter.trays:
		if tray.grab():
			return
	close_button.grab_focus()
