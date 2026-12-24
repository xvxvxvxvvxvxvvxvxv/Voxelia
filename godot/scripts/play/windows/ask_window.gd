class_name AskWindow
extends GameWindow
## Una domanda a cui rispondere: un biglietto sul banco con le risposte su assi di legno. Chiuderla senza scegliere vale −1.

signal answered(index: int)

const WIDE: float = 920.0
const MARGIN := Vector2(56.0, 44.0)

var buttons: Array[Button] = []
var _title: String
var _text: String
var _answers: PackedStringArray
var _cautious: int
var _notes: PackedStringArray
var _sheet := KraftSheet.new()
var _column := VBoxContainer.new()
var _is_answered: bool = false


## [param title], [param text] e [param answers] sono chiavi o frasi già pronte. [param cautious] è la risposta prudente: ha il focus
## all'inizio, così un tasto premuto per sbaglio non fa danni, e le altre sono rosse. Con −1 comincia la prima e pesano tutte uguali.
## [param notes], se ci sono, dicono sotto ogni risposta che cosa succederà.
func _init(title: String, text: String, answers: PackedStringArray, cautious: int = -1, notes: PackedStringArray = []) -> void:
	super()
	_title = title
	_text = text
	_answers = answers
	_cautious = cautious
	_notes = notes


func _ready() -> void:
	var dusk := ColorRect.new()
	dusk.color = Color(0.07, 0.04, 0.02, 0.5)
	dusk.set_anchors_preset(Control.PRESET_FULL_RECT)
	dusk.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dusk)
	var table: Control = ArtInterface.pin(Control.new(), Vector2(0.5, 0.5))
	add_child(table)
	table.add_child(_sheet)
	_sheet.rotation = deg_to_rad(-0.5)
	_column.add_theme_constant_override(&"separation", 16)
	_column.position = MARGIN
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(_column)
	for part: Array in [[_title, &"PageTitle"], [_text, &"Reading"]]:
		if (part[0] as String).is_empty():
			continue
		var words: Label = ArtInterface.label(part[0] as String, part[1] as StringName)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size.x = WIDE - MARGIN.x * 2.0
		_column.add_child(words)
	var gap := Control.new()
	gap.custom_minimum_size.y = 4.0
	_column.add_child(gap)
	# Le risposte brevi stanno in fila; quelle lunghe, o tante, una sotto l'altra.
	var is_row: bool = _answers.size() <= 2 and _notes.is_empty() and Array(_answers).all(func(one: String) -> bool: return tr(one).length() <= 22)
	var row: BoxContainer = HBoxContainer.new() if is_row else VBoxContainer.new()
	row.add_theme_constant_override(&"separation", 18 if is_row else 12)
	_column.add_child(row)
	for i: int in _answers.size():
		var button: Button = _button(i)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_answer.bind(i))
		row.add_child(button)
		buttons.append(button)
	_column.minimum_size_changed.connect(_arrange, CONNECT_DEFERRED)
	_arrange()
	buttons[clampi(_cautious, 0, buttons.size() - 1)].grab_focus()
	_sheet.pivot_offset = _sheet.size * 0.5
	_sheet.scale = Vector2.ONE * 0.94
	create_tween().tween_property(_sheet, ^"scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _button(index: int) -> Button:
	var is_red: bool = _cautious >= 0 and index != _cautious or _notes.is_empty() and _cautious < 0 and index == 0
	if index >= _notes.size():
		var plain := Button.new()
		plain.text = _answers[index]
		plain.theme_type_variation = &"Primary" if is_red else &"Button"
		return plain
	var plank := PlankButton.new(&"PlankMain" if is_red else &"Plank")
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
	words.add_theme_constant_override(&"separation", 1)
	plank.inside.add_child(words)
	for part: Array in [[_answers[index], &"PlankText"], [_notes[index], &"PlankNote"]]:
		var line: Label = ArtInterface.label(part[0] as String, StringName(str(part[1]) + ("Light" if is_red else "")))
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(line)
	return plank


func _arrange() -> void:
	_column.size = Vector2(WIDE - MARGIN.x * 2.0, 0.0)
	var tall: float = _column.get_combined_minimum_size().y + MARGIN.y * 2.0 + 6.0
	ArtInterface.place(_sheet, Rect2((ArtInterface.DESIGN - Vector2(WIDE, tall)) * 0.5, Vector2(WIDE, tall)))
	_sheet.pivot_offset = _sheet.size * 0.5


func _answer(index: int) -> void:
	if _is_answered:
		return
	_is_answered = true
	leave()
	answered.emit(index)


func _on_leave() -> void:
	if not _is_answered:
		_is_answered = true
		answered.emit.call_deferred(-1)
