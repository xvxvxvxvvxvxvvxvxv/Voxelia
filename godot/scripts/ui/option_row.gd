@abstract
class_name OptionRow
extends PanelContainer
## Una riga delle impostazioni: a sinistra che cosa si regola, a destra i pezzi di legno con cui si regola. La riga intera prende il
## focus; sinistra e destra cambiano il valore, da tastiera e da controller.

signal picked(value: Variant)
## La riga è sotto il puntatore o ha il focus: la pagina mostra la sua spiegazione.
signal looked_at

var help: String
var side := HFlowContainer.new()
var _line := BoxContainer.new()
var _name_label := Label.new()


func _init(text: String, explanation: String) -> void:
	help = explanation
	focus_mode = Control.FOCUS_ALL
	theme_type_variation = &"OptionRow"
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_line)
	_name_label.text = text
	_name_label.theme_type_variation = &"InkStrong"
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_line.add_child(_name_label)
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.alignment = FlowContainer.ALIGNMENT_END
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_line.add_child(side)
	theme_changed.connect(_arrange, CONNECT_DEFERRED)
	for moment: Signal in [focus_entered, focus_exited]:
		moment.connect(queue_redraw)
	focus_entered.connect(looked_at.emit)
	mouse_entered.connect(looked_at.emit)


func _ready() -> void:
	var frame: ScrollContainer = _frame()
	if frame != null:
		frame.resized.connect(_arrange)
	_arrange.call_deferred()


func _notification(what: int) -> void:
	# In un'altra lingua le stesse parole sono più lunghe.
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_arrange.call_deferred()


func _frame() -> ScrollContainer:
	var up: Node = get_parent()
	while up != null and up is not ScrollContainer:
		up = up.get_parent()
	return up as ScrollContainer


## Nome e pezzi stanno su una riga sola finché ci stanno; con le scritte grandi i pezzi scendono sotto il nome, e se serve vanno a capo.
func _arrange() -> void:
	if not is_inside_tree():
		return
	var wide: float = -side.get_theme_constant(&"h_separation")
	for piece: Node in side.get_children():
		wide += (piece as Control).get_combined_minimum_size().x + side.get_theme_constant(&"h_separation")
	var frame: ScrollContainer = _frame()
	var panel: StyleBox = get_theme_stylebox(&"panel")
	var room: float = frame.size.x - frame.get_v_scroll_bar().size.x - panel.get_minimum_size().x if frame != null else INF
	var font: Font = _name_label.get_theme_font(&"font")
	var longest: float = 0.0
	for word: String in tr(_name_label.text).split(" "):
		longest = maxf(longest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, _name_label.get_theme_font_size(&"font_size")).x)
	_line.vertical = longest + 12.0 + wide > room
	side.custom_minimum_size.x = 0.0 if _line.vertical else ceilf(wide)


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
