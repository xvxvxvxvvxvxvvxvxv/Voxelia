class_name LetterBoard
extends GameWindow
## La cassetta delle lettere: un tassello di legno per lettera, per scrivere una parola con il controller. Va bene anche con il mouse e con
## le dita, e se intanto si batte su una tastiera le lettere arrivano lo stesso.

signal written(text: String)

const ROWS: PackedStringArray = ["ABCDEFGHIJ", "KLMNOPQRST", "UVWXYZÇÑ'-", "ÀÈÉÌÒÙÄÖÜß", "0123456789"]
const CELL := Vector2(74.0, 62.0)
const GAP: float = 8.0
const PADDING: float = 34.0

var word: String
var letters: Array[Button] = []
var done_button := Button.new()
var _limit: int
var _sheet := KraftSheet.new()
var _size_button := Button.new()
var _shown := ArtInterface.label("", &"Big")
## Maiuscole o minuscole le sceglie da sola (grande a inizio parola); il tasto vale per la lettera dopo.
var _is_flipped: bool = false


func _init(start: String, limit: int, title: String) -> void:
	super()
	word = start
	_limit = limit
	mouse_filter = Control.MOUSE_FILTER_STOP
	var middle: Control = ArtInterface.pin(Control.new(), Vector2(0.0, 0.5))
	add_child(middle)
	var wide: float = ROWS[0].length() * (CELL.x + GAP) - GAP
	ArtInterface.place(_sheet, Rect2(96.0, 250.0, wide + PADDING * 2.0, 548.0))
	middle.add_child(_sheet)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", int(GAP))
	ArtInterface.place(column, Rect2(PADDING, 26.0, wide, 530.0))
	_sheet.add_child(column)
	# Con le scritte grandi i tasselli crescono, e il foglio con loro.
	column.minimum_size_changed.connect(func() -> void:
		_sheet.size.y = column.get_combined_minimum_size().y + 60.0)
	column.add_child(ArtInterface.label(title, &"Small"))
	_shown.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	column.add_child(_shown)
	var grid := GridContainer.new()
	grid.columns = ROWS[0].length()
	grid.add_theme_constant_override(&"h_separation", int(GAP))
	grid.add_theme_constant_override(&"v_separation", int(GAP))
	column.add_child(grid)
	for row: String in ROWS:
		for letter: String in row:
			var key := Button.new()
			key.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			key.theme_type_variation = &"LetterKey"
			key.custom_minimum_size = CELL
			key.set_meta(&"letter", letter)
			key.pressed.connect(func() -> void: add(key.text))
			letters.append(key)
			grid.add_child(key)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 12)
	column.add_child(foot)
	_action(foot, _size_button, "letters.case", &"", func() -> void:
		_is_flipped = not _is_flipped
		_refresh())
	_action(foot, Button.new(), "Spazio", &"", add.bind(" "))
	_action(foot, Button.new(), "letters.erase", &"", erase)
	_action(foot, done_button, "Fatto", &"Primary", leave)
	_refresh()


func _ready() -> void:
	letters[0].grab_focus()


func add(letter: String) -> void:
	if word.length() >= _limit or (letter == " " and (word.is_empty() or word.ends_with(" "))):
		return
	word += letter
	_is_flipped = false
	_refresh()
	written.emit(word)


func erase() -> void:
	word = word.left(-1)
	_is_flipped = false
	_refresh()
	written.emit(word)


func _action(row: HBoxContainer, button: Button, text: String, variant: StringName, does: Callable) -> void:
	button.text = text
	button.theme_type_variation = variant
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(does)
	row.add_child(button)


func _refresh() -> void:
	var is_start: bool = word.is_empty() or word[-1] in " -'"
	for key: Button in letters:
		var letter: String = key.get_meta(&"letter")
		key.text = letter if is_start != _is_flipped or letter == "ß" else letter.to_lower()
	# Il trattino in fondo dice quanto posto resta.
	_shown.text = word + "_".repeat(_limit - word.length())


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.is_command_or_control_pressed():
		return
	if key.unicode > 32:
		add(char(key.unicode))
	elif key.keycode == KEY_BACKSPACE:
		erase()
	else:
		return
	get_viewport().set_input_as_handled()
