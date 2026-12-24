@abstract
class_name OptionRow
extends PanelContainer
## Una riga delle impostazioni: a sinistra che cosa si regola, a destra i pezzi di legno con cui si regola. La riga intera prende il
## focus; sinistra e destra cambiano il valore, da tastiera e da controller.

signal picked(value: Variant)
## La riga è sotto il puntatore o ha il focus: la pagina mostra la sua spiegazione.
signal looked_at

var help: String
var side := HBoxContainer.new()


func _init(text: String, explanation: String) -> void:
	help = explanation
	focus_mode = Control.FOCUS_ALL
	theme_type_variation = &"OptionRow"
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	var name_label := Label.new()
	name_label.text = text
	name_label.theme_type_variation = &"InkStrong"
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(name_label)
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(side)
	for moment: Signal in [focus_entered, focus_exited]:
		moment.connect(queue_redraw)
	focus_entered.connect(looked_at.emit)
	mouse_entered.connect(looked_at.emit)


## Un passo indietro (-1) o avanti (+1).
@abstract func step(direction: int) -> void


## Il tasto di conferma: di solito passa al valore dopo.
@abstract func confirm() -> void


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_left", true):
		step(-1)
	elif event.is_action_pressed(&"ui_right", true):
		step(1)
	elif event.is_action_pressed(&"ui_accept"):
		confirm()
	else:
		return
	accept_event()


func _draw() -> void:
	if has_focus():
		draw_style_box(get_theme_stylebox(&"focus", &"OptionRow"), Rect2(Vector2.ZERO, size))
