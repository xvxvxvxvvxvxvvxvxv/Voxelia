class_name TalkWindow
extends GameWindow
## Si parla con qualcuno: il suo ritratto dal vivo, il foglio con quello che dice e, a destra, quello che gli si può chiedere.
## Che cosa dice e che cosa si può fare lo sa [Conversation]; qui si mostra e si sceglie. Il mondo resta visibile dietro.

## Un saluto detto andandosene, da mostrare fuori: la finestra intanto si chiude.
signal said(text: String)

## Quanto ci mette ogni lettera, come nell'originale.
const LETTER: float = 0.022
## Dopo un punto si riprende fiato.
const PAUSES: Dictionary[String, float] = {".": 9.0, "!": 9.0, "?": 9.0, "…": 9.0, ",": 4.0, ";": 5.0, ":": 5.0}
## Di quanto spostare la telecamera perché chi parla si veda sopra il foglio.
const ASIDE := Vector2(0.0, -0.12)
const FACE := Rect2(66.0, 556.0, 392.0, 480.0)
## Il foglio: da sinistra, larghezza, dove poggia, quanto può essere alto.
const SHEET_LEFT: float = 444.0
const SHEET_WIDE: float = 892.0
const FLOOR: float = 1036.0
const SHEET_LOW: float = 206.0
const SHEET_HIGH: float = 640.0
const MARGIN := Vector2(52.0, 34.0)
const CHOICES_LEFT: float = 1364.0
const CHOICES_WIDE: float = 500.0
const CEILING: float = 44.0
## Le opzioni che hanno un posto loro nell'elenco; le altre sono i mestieri.
const GROUPED: Array[StringName] = [&"listen", &"next", &"oath", &"quest_accept", &"quest_deliver", &"question", &"drink", &"goodbye"]
## Lo spazio attorno alle assi per il segno di matita di quella scelta.
const RING: float = 12.0

var conversation: Conversation
## Il modello di chi parla: chi apre la sua bottega mostra la stessa faccia.
var model_name: String
var portrait: Portrait
## Le opzioni come si vedono, dall'alto in basso.
var choices: Array[TalkChoice] = []
var _table := Control.new()
var _sheet := KraftSheet.new()
var _plate := PanelContainer.new()
var _name := ArtInterface.label("", &"Heading")
var _trade := ArtInterface.label("", &"Small")
var _column := VBoxContainer.new()
var _heading := ArtInterface.label("", &"Small")
var _scroll := ScrollContainer.new()
var _line := ArtInterface.label("", &"Speech")
var _notice := ArtInterface.label("", &"Small")
var _pages := PageCubes.new()
var _list_scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _quest: QuestTag
var _said: String = ""
## L'ultima cosa scelta: tornando qui da una bottega o da una pagina il focus riparte da lì.
var _last: TalkOption
## Quante lettere si leggono già, e quanto manca alla prossima.
var _shown: float = 0.0
var _wait: float = 0.0


func _init(talk: Conversation, model: String) -> void:
	super()
	conversation = talk
	model_name = model


func _ready() -> void:
	_add_dusk()
	ArtInterface.pin(_table, Vector2(0.5, 1.0))
	add_child(_table)
	_build_sheet()
	portrait = Portrait.new()
	ArtInterface.place(portrait, FACE)
	portrait.rotation = deg_to_rad(-0.8)
	_table.add_child(portrait)
	portrait.show_model(model_name, hash(conversation.npc_id))
	if conversation.is_asleep:
		portrait.sleep()
	_build_list()
	conversation.changed.connect(_refresh)
	conversation.closed.connect(_on_conversation_closed)
	_refresh()
	_come_in()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()
	elif what == NOTIFICATION_VISIBILITY_CHANGED and is_node_ready() and is_visible_in_tree():
		_take_focus.call_deferred()


# ---------------------------------------------------------------- com'è fatta
## Il mondo si abbassa dietro il foglio, senza sparire.
func _add_dusk() -> void:
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = [Color(0.07, 0.04, 0.02, 0.0), Color(0.07, 0.04, 0.02, 0.72)]
	fade.fill_from = Vector2(0.0, 0.0)
	fade.fill_to = Vector2(0.0, 1.0)
	var dusk := TextureRect.new()
	dusk.texture = fade
	dusk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dusk.set_anchors_preset(Control.PRESET_FULL_RECT)
	dusk.anchor_top = 0.36
	add_child(dusk)


func _build_sheet() -> void:
	_table.add_child(_sheet)
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_theme_constant_override(&"separation", 8)
	_sheet.add_child(_column)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override(&"separation", 18)
	_column.add_child(top)
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_child(_heading)
	top.add_child(_pages)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_column.add_child(_scroll)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Le parole prendono subito il loro posto: scrivendo non si spostano da una riga all'altra.
	_line.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_scroll.add_child(_line)
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_column.add_child(_notice)
	for node: Label in [_name, _trade, _heading, _line, _notice]:
		node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_plate.theme_type_variation = &"NamePlate"
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.rotation = deg_to_rad(-0.8)
	var names := HBoxContainer.new()
	names.add_theme_constant_override(&"separation", 14)
	_plate.add_child(names)
	names.add_child(_name)
	_trade.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	names.add_child(_trade)
	_plate.draw.connect(_draw_screws)
	_table.add_child(_plate)
	for node: Control in [_column, _line, _plate, _notice, _heading]:
		node.minimum_size_changed.connect(_arrange, CONNECT_DEFERRED)


func _build_list() -> void:
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list_scroll.follow_focus = true
	_table.add_child(_list_scroll)
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, roundi(RING))
	_list_scroll.add_child(margin)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_theme_constant_override(&"separation", 10)
	margin.add_child(_list)
	margin.minimum_size_changed.connect(_arrange, CONNECT_DEFERRED)


## Due viti d'ottone tengono la targhetta.
func _draw_screws() -> void:
	for x: float in [20.0, _plate.size.x - 20.0]:
		var at := Vector2(x, (_plate.size.y - 7.0) * 0.5)
		_plate.draw_circle(at, 7.0, Color("7a5218"), true, -1.0, true)
		_plate.draw_circle(at, 5.5, WorkshopCraft.BRASS, true, -1.0, true)
		_plate.draw_line(at + Vector2(-3.5, -2.0), at + Vector2(3.5, 2.0), Color("7a5218"), 1.5, true)


func _come_in() -> void:
	_table.modulate.a = 0.0
	_table.offset_top += 46.0
	_table.offset_bottom += 46.0
	var move: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	move.tween_property(_table, ^"modulate:a", 1.0, 0.18)
	move.tween_property(_table, ^"offset_top", -ArtInterface.DESIGN.y, 0.28)
	move.tween_property(_table, ^"offset_bottom", 0.0, 0.28)


# ---------------------------------------------------------------- che cosa si legge
func _refresh() -> void:
	_name.text = conversation.name.text()
	_trade.visible = conversation.trade != null
	_trade.text = conversation.trade.text() if conversation.trade != null else ""
	_heading.visible = conversation.heading != null
	_heading.text = conversation.heading.text() if conversation.heading != null else ""
	_pages.show_page(conversation.page, conversation.page_count)
	(_heading.get_parent() as Control).visible = _heading.visible or conversation.page_count > 0
	_notice.visible = conversation.notice != null
	_notice.text = conversation.notice.text() if conversation.notice != null else ""
	var line: String = conversation.line.unquoted()
	if line != _said:
		_say(line)
	_show_quest()
	_show_choices()
	_arrange.call_deferred()


func _say(line: String) -> void:
	_said = line
	_line.text = line
	_line.visible_characters = 0
	_scroll.scroll_vertical = 0
	_shown = 0.0
	_wait = 0.0
	if not conversation.is_asleep:
		portrait.talk(line.length() * LETTER * 1.3)


func is_saying() -> bool:
	return _line.visible_characters >= 0 and _line.visible_characters < _line.get_total_character_count()


## Tutta la frase, subito.
func finish_line() -> void:
	_line.visible_characters = -1
	portrait.hush()


func _show_quest() -> void:
	if _quest != null:
		_quest.queue_free()
		_quest = null
	if conversation.quest == null:
		return
	_quest = QuestTag.new(conversation.quest)
	_quest.rotation = deg_to_rad(0.6)
	_quest.minimum_size_changed.connect(_arrange, CONNECT_DEFERRED)
	_table.add_child(_quest)


## Le assi si rifanno, ma il focus resta sulla stessa scelta, se c'è ancora.
func _show_choices() -> void:
	var before: TalkChoice = _focused()
	var had_focus: bool = before != null or choices.is_empty()
	var place: int = choices.find(before)
	for old: TalkChoice in choices:
		_list.remove_child(old)
		old.queue_free()
	choices.clear()
	var wanted: TalkChoice
	for option: TalkOption in _in_order():
		var choice := TalkChoice.new(option, choices.size(), _purse())
		choice.pressed.connect(_choose.bind(option))
		_list.add_child(choice)
		choices.append(choice)
		if before != null and _is_same(option, before.option):
			wanted = choice
	if not had_focus:
		return
	if wanted == null or place == 0:
		wanted = _first()
	if wanted != null:
		wanted.grab_focus()


static func _is_same(option: TalkOption, other: TalkOption) -> bool:
	return option.is_enabled and option.kind == other.kind and option.id == other.id and option.index == other.index


## Se nessuno ha il focus lo prende l'ultima cosa scelta, o la prima che si può scegliere.
func _take_focus() -> void:
	if _is_leaving or not is_visible_in_tree() or get_viewport().gui_get_focus_owner() != null:
		return
	for choice: TalkChoice in choices:
		if _last != null and _is_same(choice.option, _last):
			choice.grab_focus()
			return
	if _first() != null:
		_first().grab_focus()


## La storia, poi la missione (sotto il suo cartellino), i mestieri, le domande, e in fondo il saluto.
func _in_order() -> Array[TalkOption]:
	var sorted: Array[TalkOption] = []
	for group: Array in [[&"listen", &"next", &"oath"], [&"quest_accept", &"quest_deliver"], [], [&"question", &"drink"], [&"goodbye"]]:
		sorted.append_array(conversation.options.filter(func(one: TalkOption) -> bool: return one.kind in group if not group.is_empty() else one.kind not in GROUPED))
	return sorted


func _first() -> TalkChoice:
	for choice: TalkChoice in choices:
		if not choice.disabled:
			return choice
	return null


func _focused() -> TalkChoice:
	var here: Control = get_viewport().gui_get_focus_owner()
	for choice: TalkChoice in choices:
		if choice == here:
			return choice
	return null


func _purse() -> int:
	return conversation.purse()


# ---------------------------------------------------------------- dove sta
## Il foglio cresce verso l'alto con quello che c'è scritto; le scelte stanno in basso a destra, sotto il cartellino della missione.
func _arrange() -> void:
	if not is_inside_tree():
		return
	var wide: float = SHEET_WIDE - MARGIN.x * 2.0
	_column.position = MARGIN
	# Le righe piccole si misurano alla loro larghezza vera: a larghezza zero andrebbero a capo a ogni lettera.
	for small: Label in [_heading, _notice]:
		small.custom_minimum_size.x = wide if small == _notice else 0.0
	_column.size.x = wide
	var rest: float = others_height(_column, _scroll)
	var tall: float = _line.get_combined_minimum_size().y
	_scroll.custom_minimum_size.y = minf(tall, SHEET_HIGH - MARGIN.y * 2.0 - rest)
	_column.size = Vector2(wide, 0.0)
	var high: float = clampf(_column.get_combined_minimum_size().y + MARGIN.y * 2.0 + 12.0, SHEET_LOW, SHEET_HIGH)
	ArtInterface.place(_sheet, Rect2(SHEET_LEFT, FLOOR - high, SHEET_WIDE, high))
	# Una frase corta sta in mezzo al foglio, non in cima a un vuoto.
	_column.position.y = maxf(MARGIN.y + 10.0, (high - _column.get_combined_minimum_size().y) * 0.5 + 2.0)
	_plate.size = Vector2.ZERO
	_plate.position = _sheet.position + Vector2(34.0, -_plate.get_combined_minimum_size().y + 20.0)
	var room: float = FLOOR - CEILING
	if _quest != null:
		_quest.size = Vector2(CHOICES_WIDE, _quest.custom_minimum_size.y)
		room -= _quest.size.y + 16.0
	var list: float = minf((_list_scroll.get_child(0) as Control).get_combined_minimum_size().y, room)
	ArtInterface.place(_list_scroll, Rect2(CHOICES_LEFT - RING, FLOOR - list + RING, CHOICES_WIDE + RING * 2.0, list))
	if _quest != null:
		_quest.position = Vector2(CHOICES_LEFT, _list_scroll.position.y - _quest.size.y - 6.0)


## Quanto è alto in una colonna tutto quello che non è [param open], spazi compresi: il resto è suo.
static func others_height(column: BoxContainer, open: Control) -> float:
	var tall: float = 0.0
	for child: Control in column.get_children():
		if child.visible:
			tall += (0.0 if child == open else child.get_combined_minimum_size().y) + column.get_theme_constant(&"separation")
	return tall - column.get_theme_constant(&"separation")


# ---------------------------------------------------------------- come si usa
func _process(delta: float) -> void:
	if not is_saying():
		return
	_wait -= delta
	while _wait <= 0.0 and is_saying():
		_line.visible_characters += 1
		var letter: String = _said.substr(_line.visible_characters - 1, 1)
		var is_end: bool = _said.substr(_line.visible_characters, 1) in [" ", "\n"]
		_wait += LETTER * (PAUSES.get(letter, 1.0) as float if is_end else 1.0)
	# Un testo lungo scorre da solo dietro alle parole.
	if _line.size.y > _scroll.size.y + 1.0:
		_scroll.scroll_vertical = roundi((_line.size.y - _scroll.size.y) * _line.visible_ratio)


## Mentre qualcuno parla, un tasto o un clic finisce la frase invece di scegliere: così non si risponde prima di aver letto.
func _input(event: InputEvent) -> void:
	if not is_saying():
		return
	var button := event as InputEventMouseButton
	var is_click: bool = button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT
	if is_click or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
		finish_line()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_say_goodbye()
	elif key != null and key.pressed and not key.echo and key.physical_keycode >= KEY_1 and key.physical_keycode <= KEY_9:
		var place: int = key.physical_keycode - KEY_1
		if place < choices.size() and not choices[place].disabled:
			get_viewport().set_input_as_handled()
			_choose(choices[place].option)
	elif event.is_action_pressed(&"interact") and _focused() != null:
		get_viewport().set_input_as_handled()
		_choose(_focused().option)
	elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
		# Il focus si era perso (un clic sul foglio): le frecce lo riportano alle scelte.
		if _focused() == null and _first() != null:
			_first().grab_focus()
			get_viewport().set_input_as_handled()


func _choose(option: TalkOption) -> void:
	_last = option
	conversation.choose(option)


func _say_goodbye() -> void:
	var bye: TalkOption = conversation.option(&"goodbye")
	if bye != null:
		conversation.choose(bye)
	else:
		leave()


func _on_conversation_closed(farewell: Phrase) -> void:
	if farewell != null:
		said.emit(farewell.unquoted())
	leave()


func _on_leave() -> void:
	if conversation.changed.is_connected(_refresh):
		conversation.changed.disconnect(_refresh)


## A che pagina si è: un cubetto per pagina, dipinti quelli già letti.
class PageCubes extends Control:
	const CUBE := Vector2(20.0, 22.0)
	const STEP: float = 27.0
	var page: int = 0
	var count: int = 0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func show_page(now: int, of: int) -> void:
		page = now
		count = of
		visible = of > 1
		custom_minimum_size = Vector2(STEP * of, CUBE.y)
		queue_redraw()

	func _draw() -> void:
		for i: int in count:
			var box := Rect2(Vector2(i * STEP, 0.0), CUBE)
			if i <= page:
				draw_rect(box, WorkshopCraft.RED.darkened(0.42))
				draw_rect(Rect2(box.position, CUBE - Vector2(0.0, 5.0)), WorkshopCraft.RED)
				draw_rect(Rect2(box.position, Vector2(CUBE.x, 4.0)), WorkshopCraft.RED.lightened(0.28))
			else:
				draw_rect(Rect2(box.position + Vector2(0.0, 3.0), CUBE - Vector2(0.0, 3.0)), Color(WorkshopTheme.INK, 0.2))
				draw_rect(Rect2(box.position + Vector2(0.0, 3.0), Vector2(CUBE.x, 3.0)), Color(WorkshopTheme.INK, 0.25))
