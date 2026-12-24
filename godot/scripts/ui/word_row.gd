class_name WordRow
extends OptionRow
## Una parola da scrivere. Con la tastiera basta cominciare a battere quando la riga è scelta; con il controller la conferma chiede la
## cassetta delle lettere ([LetterBoard]).

## Serve la cassetta delle lettere: chi gioca non ha una tastiera in mano.
signal board_wanted

const WIDE: float = 430.0

var field := LineEdit.new()


func _init(text: String, explanation: String, hint: String, limit: int) -> void:
	super(text, explanation)
	field.max_length = limit
	field.placeholder_text = hint
	field.custom_minimum_size.x = WIDE
	# Ci si arriva dalla riga, scrivendo o con un clic: due fermate per la stessa cosa confondono.
	field.focus_mode = Control.FOCUS_CLICK
	field.context_menu_enabled = false
	field.mouse_entered.connect(looked_at.emit)
	field.focus_entered.connect(looked_at.emit)
	field.text_changed.connect(picked.emit)
	field.text_submitted.connect(func(_text: String) -> void: grab_focus())
	side.add_child(field)


func text() -> String:
	return field.text


func write(new_text: String) -> void:
	field.text = new_text.left(field.max_length)
	picked.emit(field.text)


func step(_direction: int) -> void:
	pass


func confirm() -> void:
	if InputDevice.current == InputDevice.Kind.GAMEPAD:
		board_wanted.emit()
	else:
		_edit()


func _gui_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.is_command_or_control_pressed():
		if key.unicode > 32:
			_edit()
			field.insert_text_at_caret(char(key.unicode))
			picked.emit(field.text)
			accept_event()
			return
		if key.keycode == KEY_BACKSPACE:
			_edit()
			write(field.text.left(-1))
			field.caret_column = field.text.length()
			accept_event()
			return
	super(event)


func _edit() -> void:
	field.grab_focus()
	field.edit()
	field.caret_column = field.text.length()
