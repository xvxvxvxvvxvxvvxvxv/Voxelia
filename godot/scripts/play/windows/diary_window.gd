class_name DiaryWindow
extends GameWindow
## Il diario: un libro aperto sul banco, con quattro linguette. I frammenti della Corona, le pagine di Malakar, i segreti trovati e la
## cronaca di quello che si è scelto. Di quello che manca si vede il posto, mai il contenuto.

enum Tab { SHARDS, PAGES, SECRETS, CHRONICLE }

const TABS: Array[Array] = [["diary.shards", &"shard"], ["diary.pages", &"scroll"], ["diary.secrets", &"lock"], ["diary.chronicle", &"attack"]]
const BOOK := Rect2(110.0, 138.0, 1700.0, 876.0)
const COVER: float = 26.0
const MARGIN: float = 50.0
const PAPER := Color("e4cfa4")
const LEATHER := Color("5c3023")
const LEATHER_DARK := Color("3d1e17")
const CROWN := Vector2i(720, 380)


## Una voce dell'elenco a sinistra e quello che si legge a destra.
class Entry extends RefCounted:
	var name: Phrase
	var note: Phrase
	var text: Phrase
	var is_found: bool = true
	## Il posto fra i frammenti, o −1.
	var shard: int = -1


static var _seat_picture: ImageTexture

var journey: Journey
var tab: Tab = Tab.SHARDS
## La voce aperta e tutte quelle della linguetta.
var entries: Array[Entry] = []
var chosen: int = -1
var buttons: Array[Button] = []
var tabs: Array[Button] = []
var crown: ShardCrown
var reader: ReadingScroll
var _book := Control.new()
var _left := VBoxContainer.new()
var _right := VBoxContainer.new()
## L'ultima voce guardata in ogni linguetta: tornandoci si ritrova.
var _last: Dictionary[Tab, int] = {}


func _init(of_journey: Journey, first: Tab = Tab.SHARDS) -> void:
	super()
	journey = of_journey
	tab = first
	var dusk := ColorRect.new()
	dusk.color = Color(0.09, 0.05, 0.03, 0.5)
	dusk.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dusk)
	add_child(ArtInterface.pin(_book, Vector2(0.5, 0.5)))
	_build_tabs()
	_build_book()


func _ready() -> void:
	_show_tab(tab)
	_book.modulate.a = 0.0
	var show: Tween = create_tween().set_parallel()
	show.tween_property(_book, ^"modulate:a", 1.0, 0.16)
	show.tween_property(_book, ^"position:y", _book.position.y, 0.26).from(_book.position.y + 50.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_show_tab(tab)


# ---------------------------------------------------------------- il libro
func _build_tabs() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	ArtInterface.place(row, Rect2(BOOK.position.x + 54.0, BOOK.position.y - 72.0, BOOK.size.x - 108.0, 90.0))
	_book.add_child(row)
	row.add_child(_seat(InputGlyph.new(&"tab_previous", 36.0)))
	for i: int in TABS.size():
		var button := Button.new()
		button.text = TABS[i][0]
		button.icon = Pictogram.texture(TABS[i][1] as StringName, WorkshopTheme.INK, Color("8a6238"))
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		button.add_theme_constant_override(&"icon_max_width", 34)
		button.add_theme_constant_override(&"h_separation", 12)
		button.expand_icon = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(190.0, 74.0)
		button.pressed.connect(func() -> void: _turn_to(i as Tab))
		row.add_child(button)
		tabs.append(button)
	row.add_child(_seat(InputGlyph.new(&"tab_next", 36.0)))
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(space)
	var close := Button.new()
	close.text = "Chiudi"
	close.theme_type_variation = &"Tab"
	close.focus_mode = Control.FOCUS_NONE
	close.custom_minimum_size = Vector2(130.0, 74.0)
	close.pressed.connect(leave)
	row.add_child(close)
	row.add_child(_seat(InputGlyph.new(&"ui_cancel", 36.0)))


static func _seat(glyph: InputGlyph) -> Control:
	var seat := MarginContainer.new()
	seat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seat.add_theme_constant_override(&"margin_bottom", 22)
	glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	seat.add_child(glyph)
	return seat


func _build_book() -> void:
	var cover := WoodPlank.new(LEATHER, LEATHER_DARK)
	cover.shape(20.0, 7.0)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	ArtInterface.place(cover, BOOK)
	_book.add_child(cover)
	var half: float = BOOK.size.x * 0.5 - COVER
	for side: int in 2:
		# Il taglio delle pagine sotto: due bordi che spuntano appena.
		for under: int in [2, 1]:
			var edge := ColorRect.new()
			edge.color = PAPER.darkened(0.1 + under * 0.09)
			edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ArtInterface.place(edge, Rect2(COVER + side * half - (under * 4.0 if side == 0 else 0.0), COVER + 4.0, half + under * 4.0, BOOK.size.y - COVER * 2.0 + under * 3.0 - 4.0))
			cover.add_child(edge)
		var page := KraftSheet.new(PAPER)
		ArtInterface.place(page, Rect2(COVER + side * half, COVER, half, BOOK.size.y - COVER * 2.0))
		cover.add_child(page)
		var column: VBoxContainer = [_left, _right][side]
		column.add_theme_constant_override(&"separation", 10)
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ArtInterface.place(column, Rect2(MARGIN, 34.0, half - MARGIN * 2.0, page.size.y - 64.0))
		page.add_child(column)
	var fold := TextureRect.new()
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.offsets = [0.0, 0.46, 0.5, 0.54, 1.0]
	fade.gradient.colors = [Color(0.2, 0.1, 0.05, 0.0), Color(0.2, 0.1, 0.05, 0.3), Color(0.12, 0.06, 0.03, 0.62), Color(0.2, 0.1, 0.05, 0.3), Color(0.2, 0.1, 0.05, 0.0)]
	fold.texture = fade
	fold.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ArtInterface.place(fold, Rect2(BOOK.size.x * 0.5 - 62.0, COVER, 124.0, BOOK.size.y - COVER * 2.0))
	cover.add_child(fold)


# ---------------------------------------------------------------- le linguette
func _turn_to(which: Tab) -> void:
	if which != tab:
		tab = which
		_show_tab(tab)


func _show_tab(which: Tab) -> void:
	for i: int in tabs.size():
		tabs[i].theme_type_variation = &"TabOn" if i == which else &"Tab"
		# Con le scritte grandi la linguetta si allarga: altrimenti il segno sparirebbe per far posto al nome.
		var letters: Vector2 = tabs[i].get_theme_font(&"font").get_string_size(tr(tabs[i].text), HORIZONTAL_ALIGNMENT_LEFT, -1, tabs[i].get_theme_font_size(&"font_size"))
		tabs[i].custom_minimum_size.x = maxf(190.0, letters.x + 34.0 + 12.0 + 40.0)
	ArtInterface.empty(_left)
	ArtInterface.empty(_right)
	buttons.clear()
	entries.clear()
	crown = null
	chosen = -1
	match which:
		Tab.SHARDS:
			_list_shards()
		Tab.PAGES:
			_list_pages()
		Tab.SECRETS:
			_list_secrets()
		Tab.CHRONICLE:
			_write_chronicle()
			return
	var first: int = clampi(_last.get(which, _first_found()), 0, entries.size() - 1)
	_build_reader()
	if entries.is_empty():
		return
	buttons[first].grab_focus()
	pick(first)
	if crown != null:
		crown.show_shard(first, true)


## Si comincia dall'ultima cosa trovata: di solito è quella che si vuole rileggere.
func _first_found() -> int:
	for i: int in range(entries.size() - 1, -1, -1):
		if entries[i].is_found:
			return i
	return 0


func _build_reader() -> void:
	if tab == Tab.SHARDS:
		crown = ShardCrown.new(journey.shards, CROWN)
		crown.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_right.add_child(crown)
	reader = ReadingScroll.new()
	reader.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right.add_child(reader)


func pick(index: int) -> void:
	if index == chosen or index < 0 or index >= entries.size():
		return
	chosen = index
	_last[tab] = index
	for i: int in buttons.size():
		buttons[i].theme_type_variation = &"PlaqueOn" if i == index else &"Plaque"
	if crown != null:
		crown.show_shard(index)
	ArtInterface.empty(reader)
	var column := _column(8)
	reader.add_child(column)
	var entry: Entry = entries[index]
	column.add_child(_line(entry.name.text(), &"Big"))
	if entry.note != null:
		column.add_child(_line(entry.note.text(), &"Small"))
	if entry.text != null:
		var text: Label = _line(entry.text.text(), &"Reading")
		text.modulate.a = 0.0
		text.create_tween().tween_property(text, ^"modulate:a", 1.0, 0.18)
		column.add_child(text)
		_finish(column)
	reader.scroll_vertical = 0


## Lo svolazzo in fondo, solo se ci sta: non deve far scorrere una pagina che si legge già tutta. Le misure si sanno dal fotogramma dopo.
func _finish(column: VBoxContainer) -> void:
	await get_tree().process_frame
	if is_instance_valid(column) and column.is_inside_tree() and column.size.y + Flourish.TALL + 8.0 <= reader.size.y:
		column.add_child(Flourish.new())


# ---------------------------------------------------------------- che cosa c'è scritto
func _list_shards() -> void:
	var order: Array = GameTables.list("dungeon", "SHARDS")
	for i: int in order.size():
		var id: String = order[i]
		var entry := Entry.new()
		entry.name = _dungeon(id)
		entry.shard = i
		entry.is_found = id in journey.shards
		entry.note = Phrase.new("diary.shard_found" if entry.is_found else "diary.shard_missing")
		entry.text = Phrase.new(GameTables.table("storia", "SHT")[id] if entry.is_found else GameTables.table("dungeon", "DGH")[id])
		entries.append(entry)
	_fill_list("Frammenti della Corona", journey.shards.size(), order.size())


func _list_pages() -> void:
	var pages: Dictionary = GameTables.table("storia", "LORE")
	for id: String in pages:
		var entry := Entry.new()
		entry.is_found = id in journey.lore
		var place: Phrase = _dungeon(id.rstrip("0123456789"))
		entry.name = Phrase.new(pages[id][0]) if entry.is_found else Phrase.new("???")
		entry.note = place if entry.is_found else null
		entry.text = Phrase.new(pages[id][1]) if entry.is_found else Phrase.new("diary.page_missing", [place])
		entries.append(entry)
	_fill_list("diary.malakar_pages", journey.lore.size(), pages.size())


func _list_secrets() -> void:
	var all: Dictionary = GameTables.table("segreti", "SECD")
	for id: String in journey.secrets:
		var entry := Entry.new()
		entry.name = Phrase.new(all[id][4])
		entry.text = Phrase.new(all[id][5])
		entries.append(entry)
	_fill_list("diary.secrets", journey.secrets.size(), all.size())
	var left: int = all.size() - journey.secrets.size()
	if left > 0:
		_left.add_child(_line(tr("diary.secrets_left" if journey.secrets.size() > 0 else "diary.no_secrets").format([left]), &"Small"))


func _fill_list(title: String, have: int, total: int) -> void:
	_left.add_child(_head(title, "%d/%d" % [have, total]))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left.add_child(scroll)
	# Il contorno della matita esce dal bottone: senza margine la lista lo taglierebbe.
	var frame := MarginContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		frame.add_theme_constant_override(side, 8)
	scroll.add_child(frame)
	var column := _column(8)
	frame.add_child(column)
	for i: int in entries.size():
		column.add_child(_plaque(i))


func _plaque(index: int) -> Button:
	var entry: Entry = entries[index]
	var button := Button.new()
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.theme_type_variation = &"Plaque"
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.text = entry.name.text()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not entry.is_found:
		button.modulate.a = 0.72
	if entry.shard >= 0:
		# La gemma si disegna sopra un'icona vuota, che tiene il posto.
		button.icon = _gem_seat()
		button.add_theme_constant_override(&"h_separation", 14)
		button.custom_minimum_size.y = 84.0
		button.draw.connect(func() -> void: ShardCrown.draw_gem(button, Vector2(38.0, button.size.y * 0.5 - 2.0), 19.0, ShardCrown.COLORS[entry.shard], entry.is_found))
	button.focus_entered.connect(pick.bind(index))
	button.pressed.connect(pick.bind(index))
	buttons.append(button)
	return button


static func _gem_seat() -> Texture2D:
	if _seat_picture == null:
		_seat_picture = ImageTexture.create_from_image(Image.create_empty(44, 44, false, Image.FORMAT_RGBA8))
	return _seat_picture


# ---------------------------------------------------------------- la cronaca
func _write_chronicle() -> void:
	var deeds: Deeds = journey.deeds
	var way: Dictionary = GameTables.table("storia", "STP")[str(deeds.path())]
	var left: VBoxContainer = _reading(_left)
	left.add_child(_line(way["n"], &"Big", true))
	left.add_child(_line(way["d"], &"Ink", true))
	left.add_child(PathScale.new(deeds.karma()))
	left.add_child(_line("diary.lords", &"Heading", true))
	if deeds.lords.is_empty():
		left.add_child(_line("diary.no_lords", &"Small", true))
	for id: String in deeds.lords:
		var is_spared: bool = deeds.lords[id] > 0
		var boss: String = GameTables.table("nemici", "E")[GameTables.table("dungeon", "DG")[id]["boss"]]["n"]
		left.add_child(_row(tr(boss), tr("diary.spared" if is_spared else "diary.finished"), &"heart" if is_spared else &"attack"))
	var kind: int = deeds.dilemmas.values().count(1)
	if not deeds.dilemmas.is_empty():
		left.add_child(_gap())
		left.add_child(_line("diary.dilemmas", &"Heading", true))
		left.add_child(_row(tr("diary.dilemmas_kind"), str(kind), &"heart"))
		left.add_child(_row(tr("diary.dilemmas_hard"), str(deeds.dilemmas.size() - kind), &"attack"))
	var right: VBoxContainer = _reading(_right)
	right.add_child(_line("diary.journey", &"Big", true))
	var done: int = 0
	for times: int in journey.quests.done.values():
		done += times
	for row: Array in [["diary.playtime", PauseWindow.time_played(journey.playtime), &"play"], ["diary.days", str(journey.clock.day()), &"target"],
			["Nemici sconfitti", str(journey.kills), &"skull"], ["diary.quests_done", str(done), &"scroll"]]:
		right.add_child(_row(tr(row[0] as String), row[1] as String, row[2] as StringName))
	right.add_child(_gap())
	right.add_child(_line("Dungeon", &"Heading", true))
	var all: Dictionary = GameTables.table("dungeon", "DG")
	for id: String in all:
		var cycle: int = journey.runs.get(id, 0)
		var wins: int = journey.wins.get(id, 0)
		# Quelli che la storia non ha ancora nominato restano fuori: dirne il nome sarebbe raccontare il seguito.
		if id in GameTables.list("dungeon", "SHARDS") or id == "cittadella" or cycle + wins > 0:
			var level: String = tr("Livello {0}").format([int(all[id]["lv"]) + cycle * 3])
			right.add_child(_row(_dungeon(id).text(), level if cycle + wins == 0 else "%s · %s" % [level, tr("ciclo {0} · vittorie {1}").format([cycle + 1, wins])], &"" if wins == 0 else &"check"))
	for scroll: ReadingScroll in [left.get_parent().get_parent(), right.get_parent().get_parent()]:
		# Le misure si sanno dal fotogramma dopo.
		_let_scroll.call_deferred(scroll)


## Se qualcosa non ci sta, le frecce devono poterlo scorrere. Quando arriva la chiamata il foglio può non esserci più.
func _let_scroll(node: Variant) -> void:
	if not is_instance_valid(node) or not is_inside_tree():
		return
	var scroll := node as ReadingScroll
	if scroll.is_long() and get_viewport().gui_get_focus_owner() == null:
		scroll.focus_mode = Control.FOCUS_ALL
		scroll.grab_focus()


## Bilancia fra misericordia e spada: un cubetto che scorre su una riga, con le due soglie che cambiano la via.
class PathScale extends Control:
	const REACH: float = 11.0
	var _weight: int

	func _init(karma: int) -> void:
		_weight = karma
		custom_minimum_size.y = 86.0
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var middle: float = size.x * 0.5
		var span: float = middle - 58.0
		var line: float = 44.0
		var turn: float = Deeds.TURNING / REACH * span
		for part: Array in [[-span, -turn, WorkshopCraft.RED], [-turn, turn, WorkshopCraft.MUSTARD], [turn, span, WorkshopCraft.BLUE]]:
			var box := Rect2(middle + (part[0] as float), line - 7.0, (part[1] as float) - (part[0] as float), 14.0)
			draw_rect(box, (part[2] as Color).darkened(0.35))
			draw_rect(Rect2(box.position, Vector2(box.size.x, 10.0)), part[2] as Color)
		for tick: float in [-turn, turn]:
			draw_rect(Rect2(middle + tick - 2.0, line - 14.0, 4.0, 28.0), WorkshopTheme.INK)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		draw_texture_rect(Pictogram.texture(&"attack", WorkshopTheme.INK, WorkshopCraft.RED), Rect2(4.0, line - 20.0, 40.0, 40.0), false)
		draw_texture_rect(Pictogram.texture(&"heart", WorkshopCraft.BLUE, WorkshopCraft.BLUE.lightened(0.4)), Rect2(size.x - 44.0, line - 20.0, 40.0, 40.0), false)
		var at := Vector2(middle + clampf(_weight / REACH, -1.0, 1.0) * span, line)
		draw_rect(Rect2(at - Vector2(17.0, 19.0), Vector2(34.0, 40.0)), Color("4a3123"))
		draw_rect(Rect2(at - Vector2(14.0, 17.0), Vector2(28.0, 29.0)), WorkshopCraft.BIRCH_LIGHT)
		draw_rect(Rect2(at - Vector2(14.0, 17.0), Vector2(28.0, 5.0)), WorkshopCraft.BIRCH_LIGHT.lightened(0.4))


## Lo svolazzo di penna in fondo a una pagina: dice che è finita lì.
class Flourish extends Control:
	## Già mischiato con la carta: con la trasparenza i pezzetti del tratto si vedrebbero uno per uno.
	const INK := Color("a08158")
	const TALL: float = 96.0

	func _init() -> void:
		custom_minimum_size.y = TALL
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var middle := Vector2(size.x * 0.5, 58.0)
		for side: float in [-1.0, 1.0]:
			var stroke: PackedVector2Array = []
			for i: int in 25:
				var t: float = i / 24.0
				stroke.append(middle + Vector2(side * (22.0 + 128.0 * t), sin(t * TAU) * -9.0))
			# In fondo il tratto si arrotola su se stesso.
			var hub: Vector2 = stroke[-1] + Vector2(0.0, -13.0)
			for i: int in range(1, 30):
				var t: float = i / 29.0
				stroke.append(hub + Vector2(side * sin(t * 8.6), cos(t * 8.6)) * lerpf(13.0, 2.5, t))
			draw_polyline(stroke, INK, 2.6, true)
			draw_circle(stroke[-1], 3.4, INK, true, -1.0, true)
		for one: Array in [[0.0, 8.0], [-15.0, 3.6], [15.0, 3.6]]:
			var at: Vector2 = middle + Vector2(one[0] as float, 0.0)
			var half: float = one[1]
			draw_colored_polygon([at + Vector2(0.0, -half * 1.3), at + Vector2(half, 0.0), at + Vector2(0.0, half * 1.3), at + Vector2(-half, 0.0)], INK)


# ---------------------------------------------------------------- mattoncini
static func _dungeon(id: String) -> Phrase:
	return Phrase.new(GameTables.table("dungeon", "DG")[id]["n"])


static func _column(gap: int) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", gap)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return column


## Una colonna che scorre se non ci sta, dentro una pagina del libro.
func _reading(page: VBoxContainer) -> VBoxContainer:
	var scroll := ReadingScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	var frame := MarginContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: StringName in [&"margin_left", &"margin_right"]:
		frame.add_theme_constant_override(side, 10)
	scroll.add_child(frame)
	var column := _column(8)
	frame.add_child(column)
	return column


static func _line(text: String, variant: StringName, translated: bool = false) -> Label:
	var node: Label = ArtInterface.label(text, variant)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not translated:
		node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return node


## Un po' d'aria prima di un titolo nuovo.
static func _gap() -> Control:
	var air := Control.new()
	air.custom_minimum_size.y = 14.0
	air.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return air


## Titolo e conto sulla stessa riga.
static func _head(title: String, count: String) -> Control:
	var row := HBoxContainer.new()
	row.add_child(_line(title, &"Big", true))
	var number: Label = ArtInterface.label(count, &"Big")
	number.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(ArtInterface.inked(number, WorkshopCraft.RED))
	return row


static func _row(text: String, value: String, icon: StringName) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	var mark := TextureRect.new()
	mark.custom_minimum_size = Vector2(30.0, 30.0)
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if icon != &"":
		mark.texture = Pictogram.texture(icon, WorkshopTheme.INK, Color("9a6d40"))
	row.add_child(mark)
	row.add_child(_line(text, &"Ink"))
	var number: Label = ArtInterface.label(value, &"InkStrong")
	number.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	row.add_child(number)
	return row


# ---------------------------------------------------------------- le mani
func _unhandled_input(event: InputEvent) -> void:
	for turn: Array in [[&"tab_next", 1], [&"tab_previous", -1]]:
		if event.is_action_pressed(turn[0] as StringName):
			get_viewport().set_input_as_handled()
			_turn_to(posmod(tab + (turn[1] as int), TABS.size()) as Tab)
			return
	if event.is_action_pressed(&"diary"):
		get_viewport().set_input_as_handled()
		leave()
	else:
		super(event)
