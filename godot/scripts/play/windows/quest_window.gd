class_name QuestWindow
extends GameWindow
## Le missioni: un quadro di panno con appuntati il foglio della storia e un cartellino per ogni missione in corso. Quello scelto si apre e
## mostra tutto; gli altri dicono solo a che punto sono.

const BOARD := Rect2(90.0, 60.0, 1740.0, 960.0)
const FRAME: float = 26.0
const STORY := Rect2(70.0, 62.0, 640.0, 830.0)
const CARDS := Rect2(764.0, 50.0, 916.0, 850.0)


## Una missione in corso, appuntata con uno spillo.
class Card extends PanelContainer:
	signal picked
	signal abandoned
	var quest: QuestLog.Active
	var is_open: bool = false
	var is_asking: bool = false
	## Il cartellino sotto, o null.
	var next: Control
	var abandon := Button.new()
	var keep := Button.new()
	var _level: int
	var _lines := VBoxContainer.new()
	var _over := Control.new()

	func _init(of_quest: QuestLog.Active, level: int, lean: float) -> void:
		quest = of_quest
		_level = level
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
		rotation = deg_to_rad(lean)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(KraftSheet.new(Color("e0c796") if quest.is_ready() else KraftSheet.KRAFT))
		var frame := MarginContainer.new()
		for side: Array in [[&"margin_left", 30], [&"margin_right", 26], [&"margin_top", 22], [&"margin_bottom", 18]]:
			frame.add_theme_constant_override(side[0] as StringName, side[1] as int)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(frame)
		_lines.add_theme_constant_override(&"separation", 6)
		_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(_lines)
		_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_over.draw.connect(_draw_over)
		add_child(_over)
		abandon.theme_type_variation = &"Quiet"
		abandon.pressed.connect(func() -> void:
			if is_asking:
				abandoned.emit()
			else:
				ask(true))
		keep.text = "quests.keep"
		keep.pressed.connect(func() -> void: ask(false))
		focus_entered.connect(func() -> void:
			picked.emit()
			_over.queue_redraw())
		focus_exited.connect(_over.queue_redraw)
		_write()

	## I bottoni di un cartellino chiuso non hanno genitore: vanno via con lui.
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			for button: Button in [abandon, keep]:
				if is_instance_valid(button) and button.get_parent() == null:
					button.free()

	func open(wanted: bool) -> void:
		if wanted != is_open:
			is_open = wanted
			is_asking = false
			_write()

	## Chiede conferma sul cartellino stesso. Il focus va su «Tienila»: premere due volte per sbaglio non butta via niente.
	func ask(wanted: bool) -> void:
		is_asking = wanted
		_write()
		(keep if wanted else abandon).grab_focus()

	func _write() -> void:
		for button: Button in [abandon, keep]:
			if button.get_parent() != null:
				button.get_parent().remove_child(button)
		ArtInterface.empty(_lines)
		var top := HBoxContainer.new()
		top.add_theme_constant_override(&"separation", 18)
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lines.add_child(top)
		var names := VBoxContainer.new()
		names.add_theme_constant_override(&"separation", -2)
		names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		names.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(names)
		names.add_child(QuestWindow.line(quest.title().text(), &"Heading"))
		names.add_child(QuestWindow.line(tr("quests.from").format([QuestLog.person(quest.giver).text()]), &"Small"))
		if is_open:
			_lines.add_child(QuestWindow.line(tr(QuestLog.info(quest.id)["tx"] as String), &"Ink"))
		_lines.add_child(_progress())
		if is_open:
			_lines.add_child(_foot())
		_link()

	## I bottoni stanno dentro il cartellino, e lì le frecce da sole non entrano: la strada si dice a mano.
	func _link() -> void:
		focus_neighbor_bottom = ^""
		if not is_open or not is_inside_tree():
			return
		var first: Button = keep if is_asking else abandon
		focus_neighbor_bottom = get_path_to(first)
		for button: Button in [abandon, keep]:
			if button.get_parent() == null:
				continue
			button.focus_neighbor_top = button.get_path_to(self)
			button.focus_neighbor_bottom = button.get_path_to(next) if next != null else button.get_path_to(button)
			button.focus_neighbor_left = button.get_path_to(first)
			button.focus_neighbor_right = button.get_path_to(abandon)

	func _progress() -> Control:
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 14)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if quest.is_ready():
			var mark := TextureRect.new()
			mark.texture = Pictogram.texture(&"check", Color("3c6b3a"), Color("3c6b3a"))
			mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			mark.custom_minimum_size = Vector2(32.0, 32.0)
			mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(mark)
			row.add_child(QuestWindow.line(tr("quests.ready").format([QuestLog.person(quest.giver).text()]), &"InkStrong"))
			return row
		var told: String = quest.progress().text()
		if quest.needed() > 1:
			row.add_child(CubeTally.new(quest.count, quest.needed(), WorkshopCraft.RED))
		else:
			told = told.left(1).to_upper() + told.substr(1)
		row.add_child(QuestWindow.line(told, &"InkStrong"))
		return row

	func _foot() -> Control:
		var row := HFlowContainer.new()
		row.add_theme_constant_override(&"h_separation", 16)
		row.add_theme_constant_override(&"v_separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_asking:
			var question: Label = QuestWindow.line(tr("quests.abandon_ask"), &"Ink")
			question.custom_minimum_size.x = 380.0
			row.add_child(question)
			row.add_child(keep)
		else:
			var prize: Vector2i = QuestLog.reward(quest.id, _level)
			var coins := TextureRect.new()
			coins.texture = Pictogram.texture(&"coin", Color("8a5a17"), WorkshopCraft.MUSTARD)
			coins.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			coins.custom_minimum_size = Vector2(32.0, 32.0)
			coins.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			coins.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			row.add_child(coins)
			row.add_child(QuestWindow.line(tr("quests.reward").format([prize.x, prize.y]), &"InkStrong"))
		abandon.text = "quests.abandon_yes" if is_asking else "Abbandona"
		row.add_child(abandon)
		return row

	func _gui_input(event: InputEvent) -> void:
		var button := event as InputEventMouseButton
		if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
			grab_focus()
			accept_event()

	func _draw_over() -> void:
		QuestWindow.draw_pin(_over, Vector2(size.x * 0.5, 6.0))
		if has_focus():
			get_theme_stylebox(&"focus", &"Button").draw(_over.get_canvas_item(), Rect2(Vector2.ZERO, _over.size))


var journey: Journey
var cards: Array[Card] = []
var close := Button.new()
var _sheet := ArtInterface.pin(Control.new(), Vector2(0.5, 0.5))
var _story := KraftSheet.new(Color("ddc08d"))
var _list := VBoxContainer.new()


func _init(of_journey: Journey) -> void:
	super()
	journey = of_journey
	var dusk := ColorRect.new()
	dusk.color = Color(0.09, 0.05, 0.03, 0.45)
	dusk.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dusk)
	add_child(_sheet)
	var board := WoodPlank.new(WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK, 0.0, 4.0)
	board.shape(14.0, 8.0)
	board.mouse_filter = Control.MOUSE_FILTER_STOP
	ArtInterface.place(board, BOARD)
	_sheet.add_child(board)
	var felt := KraftSheet.new(WorkshopCraft.FELT)
	ArtInterface.place(felt, Rect2(FRAME, FRAME, BOARD.size.x - FRAME * 2.0, BOARD.size.y - FRAME * 2.0))
	board.add_child(felt)
	_story.rotation = deg_to_rad(-0.7)
	ArtInterface.place(_story, STORY)
	board.add_child(_story)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	ArtInterface.place(scroll, CARDS)
	board.add_child(scroll)
	var frame := MarginContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		frame.add_theme_constant_override(side, 18)
	scroll.add_child(frame)
	_list.add_theme_constant_override(&"separation", 22)
	frame.add_child(_list)
	close.text = "Chiudi"
	close.theme_type_variation = &"Quiet"
	close.pressed.connect(leave)


func _ready() -> void:
	_write()
	_sheet.modulate.a = 0.0
	var show: Tween = create_tween().set_parallel()
	show.tween_property(_sheet, ^"modulate:a", 1.0, 0.16)
	show.tween_property(_sheet, ^"position:y", _sheet.position.y, 0.26).from(_sheet.position.y + 50.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_write()


func _write() -> void:
	_write_story()
	_write_cards(0)


# ---------------------------------------------------------------- la storia
func _write_story() -> void:
	ArtInterface.empty(_story_column())
	var column: VBoxContainer = _story_column()
	var story: StoryProgress = journey.story
	column.add_child(line(tr("Storia"), &"Small"))
	var at: Vector2i = story.place()
	var chapters: Array = GameTables.list("atto1", "A1C")
	if at == StoryProgress.NOWHERE:
		column.add_child(line(story.goal().text(), &"Reading"))
	else:
		column.add_child(line(tr("Atto I"), &"PageTitle"))
		for i: int in at.x:
			column.add_child(Step.new(tr(chapters[i]["ti"] as String), Step.DONE))
		column.add_child(line(tr("quests.chapter").format([at.x + 1, chapters.size()]), &"Small"))
		column.add_child(line(story.chapter_title().text(), &"Heading"))
		var steps: Array = chapters[at.x]["passi"]
		for i: int in steps.size():
			# Quello che viene dopo non si racconta: si vede solo che c'è ancora strada.
			column.add_child(Step.new(tr(steps[i]["ti"] as String) if i <= at.y else "…", Step.DONE if i < at.y else Step.NOW if i == at.y else Step.NEXT, i == steps.size() - 1))
			if i == at.y:
				var now := MarginContainer.new()
				now.add_theme_constant_override(&"margin_left", 48)
				now.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var lines := VBoxContainer.new()
				lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
				now.add_child(lines)
				lines.add_child(line(story.goal().text(), &"Ink"))
				if steps[i]["t"] in ["kill", "col"] and story.is_ready():
					lines.add_child(CubeTally.new(story.count, int(steps[i]["n"]), WorkshopCraft.RED))
				column.add_child(now)
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(space)
	column.add_child(line(tr("Frammenti della Corona"), &"Small"))
	column.add_child(Gems.new(journey.shards))


## La colonna del foglio: scorre, se con le scritte grandi non ci sta.
func _story_column() -> VBoxContainer:
	if _story.has_node(^"Reading"):
		return _story.get_node(^"Reading").get_child(0) as VBoxContainer
	var scroll := ReadingScroll.new()
	scroll.name = "Reading"
	ArtInterface.place(scroll, Rect2(36.0, 40.0, STORY.size.x - 66.0, STORY.size.y - 74.0))
	_story.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 8)
	scroll.add_child(column)
	var pin := Control.new()
	pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pin.draw.connect(func() -> void: draw_pin(pin, Vector2(STORY.size.x * 0.5, 14.0)))
	_story.add_child(pin)
	return column


## Un passo della storia: fatto, da fare adesso, o ancora lontano.
class Step extends HBoxContainer:
	enum { DONE, NOW, NEXT }
	var _state: int
	var _is_last: bool
	var _mark := Control.new()

	func _init(text: String, state: int, is_last: bool = true) -> void:
		_state = state
		_is_last = is_last
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_theme_constant_override(&"separation", 16)
		_mark.custom_minimum_size = Vector2(32.0, 34.0)
		_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_mark.draw.connect(_draw_mark)
		add_child(_mark)
		var label: Label = QuestWindow.line(text, &"InkStrong" if state == NOW else &"Ink")
		label.modulate.a = 1.0 if state == NOW else 0.72
		add_child(label)

	func _draw_mark() -> void:
		var middle := Vector2(16.0, 18.0)
		match _state:
			DONE:
				_mark.draw_texture_rect(Pictogram.texture(&"check", Color("3c6b3a"), Color("3c6b3a")), Rect2(0.0, 2.0, 32.0, 32.0), false)
			NOW:
				QuestWindow.draw_pin(_mark, middle, 13.0)
			NEXT:
				_mark.draw_circle(middle, 8.0, Color(WorkshopTheme.INK, 0.3), false, 3.0, true)


## I sei posti della Corona.
class Gems extends Control:
	var _shards: Array[String]

	func _init(shards: Array[String]) -> void:
		_shards = shards
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(6.0 * 56.0, 54.0)

	func _draw() -> void:
		var order: Array = GameTables.list("dungeon", "SHARDS")
		for i: int in order.size():
			ShardCrown.draw_gem(self, Vector2(26.0 + i * 56.0, 28.0), 21.0, ShardCrown.COLORS[i], order[i] in _shards)


# ---------------------------------------------------------------- le secondarie
func _write_cards(focused: int) -> void:
	if close.get_parent() != null:
		close.get_parent().remove_child(close)
	ArtInterface.empty(_list)
	cards.clear()
	var head := HBoxContainer.new()
	var title: Label = ArtInterface.inked(line(tr("quests.side"), &"PageTitle"), WorkshopCraft.CHALK)
	head.add_child(title)
	head.add_theme_constant_override(&"separation", 14)
	head.add_child(close)
	var key := InputGlyph.new(&"ui_cancel", 36.0)
	key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(key)
	close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_list.add_child(head)
	for i: int in journey.quests.active.size():
		var card := Card.new(journey.quests.active[i], journey.hero.level, [0.35, -0.3, 0.25, -0.35, 0.3][i % 5] as float)
		card.picked.connect(_open_card.bind(card))
		card.abandoned.connect(_abandon.bind(card))
		if not cards.is_empty():
			cards[-1].next = card
		cards.append(card)
		_list.add_child(card)
	if cards.is_empty():
		var note := PanelContainer.new()
		note.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
		note.rotation = deg_to_rad(0.5)
		note.add_child(KraftSheet.new())
		var frame := MarginContainer.new()
		for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
			frame.add_theme_constant_override(side, 34)
		frame.add_child(line(tr("quests.none"), &"Reading"))
		note.add_child(frame)
		_list.add_child(note)
		close.grab_focus()
		return
	cards[clampi(focused, 0, cards.size() - 1)].grab_focus()


func _open_card(card: Card) -> void:
	for one: Card in cards:
		one.open(one == card)


func _abandon(card: Card) -> void:
	var place: int = cards.find(card)
	journey.abandon_quest(card.quest.giver)
	_write_cards.call_deferred(place)


# ---------------------------------------------------------------- mattoncini
static func line(text: String, variant: StringName) -> Label:
	var node: Label = ArtInterface.label(text, variant)
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


## Uno spillo d'ottone visto dall'alto, con la sua ombra.
static func draw_pin(canvas: CanvasItem, at: Vector2, radius: float = 12.0) -> void:
	canvas.draw_circle(at + Vector2(4.0, 7.0), radius, Color(0.08, 0.04, 0.02, 0.35), true, -1.0, true)
	canvas.draw_circle(at, radius, WorkshopCraft.RED.darkened(0.35), true, -1.0, true)
	canvas.draw_circle(at - Vector2(0.5, 1.0), radius - 2.0, WorkshopCraft.RED, true, -1.0, true)
	canvas.draw_circle(at - Vector2(radius, radius) * 0.32, radius * 0.28, Color(1.0, 0.86, 0.78, 0.85), true, -1.0, true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"quests"):
		get_viewport().set_input_as_handled()
		leave()
	elif event.is_action_pressed(&"ui_cancel") and cards.any(func(card: Card) -> bool: return card.is_asking):
		# Tornare indietro da una domanda non chiude la finestra.
		for card: Card in cards:
			if card.is_asking:
				card.ask(false)
		get_viewport().set_input_as_handled()
	else:
		super(event)
