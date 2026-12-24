class_name MenuPage
extends GameWindow
## Un foglio grande appoggiato sul banco: titolo, contenuto che scorre se non ci sta, una riga di spiegazione e «Indietro». La usano il
## menu principale e la pausa.

const BOX := Rect2(96.0, 70.0, 960.0, 940.0)
const MARGIN: float = 48.0
const SCROLL_STEP: int = 120

var body := VBoxContainer.new()
var scroll := ScrollContainer.new()
var back := Button.new()
## La riga dei bottoni in fondo, che non scorre: comincia da «Indietro».
var foot := HBoxContainer.new()
var _box: Rect2
var _sheet := KraftSheet.new()
var _hint: Label = ArtInterface.label("", &"Small")


func _init(title: String, box: Rect2 = BOX) -> void:
	super()
	_box = box
	ArtInterface.pin(self, Vector2(0.0, 0.5))
	ArtInterface.place(_sheet, _box)
	add_child(_sheet)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 12)
	ArtInterface.place(column, Rect2(MARGIN, 34.0, _box.size.x - MARGIN * 2.0, _box.size.y - 76.0))
	_sheet.add_child(column)
	var head := ArtInterface.label(title, &"PageTitle")
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(head)
	# Serve anche a trovare con le frecce le righe che non si vedono ancora.
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 6)
	scroll.add_child(body)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.theme_changed.connect(_reserve_hint)
	column.add_child(_hint)
	scroll.resized.connect(_keep_in_sight, CONNECT_DEFERRED)
	back.text = "Indietro"
	back.theme_type_variation = &"Quiet"
	back.pressed.connect(leave)
	foot.add_theme_constant_override(&"separation", 16)
	foot.add_child(back)
	column.add_child(foot)


## Un foglio piccolo che con le scritte grandi si allunga, sopra e sotto: [param extra] pixel se fossero grandi il doppio.
static func grown(box: Rect2, extra: float) -> Rect2:
	var more: float = maxf(0.0, Settings.current.text_scale - 1.0) * extra
	var tall: float = minf(BOX.size.y, box.size.y + more)
	return Rect2(box.position.x, clampf(box.position.y - (tall - box.size.y) * 0.5, BOX.position.y, BOX.end.y - tall), box.size.x, tall)


func _ready() -> void:
	get_viewport().gui_focus_changed.connect(_keep_in_sight.unbind(1), CONNECT_DEFERRED)
	var first: Control = body.find_next_valid_focus() if body.get_child_count() > 0 else null
	(first if first != null and body.is_ancestor_of(first) else back).grab_focus()
	_sheet.position.x = -_box.size.x - 60.0
	create_tween().tween_property(_sheet, ^"position:x", _box.position.x, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Due righe sempre: se la spiegazione si allungasse, il contenuto si accorcerebbe sotto gli occhi.
func _reserve_hint() -> void:
	_hint.custom_minimum_size.y = 2.0 * (_hint.get_line_height() + _hint.get_theme_constant(&"line_spacing"))


## Tiene in vista la riga scelta. Da solo, «follow_focus» si ferma qualche pixel prima della fine.
func _keep_in_sight() -> void:
	# Le misure nuove valgono dal fotogramma dopo: prima la barra non saprebbe fin dove può scendere.
	if is_inside_tree() and not get_tree().process_frame.is_connected(_scroll_to_focus):
		get_tree().process_frame.connect(_scroll_to_focus, CONNECT_ONE_SHOT)


func _scroll_to_focus() -> void:
	var here: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if here == null or not body.is_ancestor_of(here):
		return
	var top: float = here.global_position.y - body.global_position.y
	scroll.scroll_vertical = clampi(scroll.scroll_vertical, ceili(top + here.size.y - scroll.size.y), floori(top))


func explain(text: String) -> void:
	_hint.theme_type_variation = &"Small"
	_hint.text = text


## Come [method explain], ma per una cosa successa: si scrive più forte.
func tell(message: Phrase) -> void:
	_hint.theme_type_variation = &"InkStrong"
	_hint.text = message.text()


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if _is_leaving:
		return
	if event.is_action_pressed(&"ui_down", true):
		scroll.scroll_vertical += SCROLL_STEP
	elif event.is_action_pressed(&"ui_up", true):
		scroll.scroll_vertical -= SCROLL_STEP
	elif not (event.is_action(&"ui_left") or event.is_action(&"ui_right")):
		return
	get_viewport().set_input_as_handled()
