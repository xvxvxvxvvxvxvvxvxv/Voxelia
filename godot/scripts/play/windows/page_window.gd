class_name PageWindow
extends GameWindow
## Una pagina da leggere con calma: il diario di Malakar, un frammento che ricorda, una lapide, le parole del Re. Il sigillo dice da dove
## viene, e con lui cambia la carta.

## Per ogni sigillo: il segno impresso, il colore della carta, della cera e dell'inchiostro.
const SEALS: Dictionary[StringName, Array] = {
	&"": [&"", "e6cfa2", "c23b2c", "2e1d13"],
	&"crown": [&"crown", "ecd9b0", "a8261c", "2e1d13"],
	&"skull": [&"skull", "cfc09c", "2c2530", "241a1c"],
	&"grave": [&"", "a9a8a2", "5a5a58", "22242a"],
	&"story": [&"story", "e6cfa2", "2f6f8f", "2e1d13"],
}
const WIDE: float = 1000.0
const HIGH: float = 940.0
const LOW: float = 380.0
const MARGIN := Vector2(96.0, 64.0)
const WAX: float = 62.0
const SCROLL_STEP: int = 90
## Tenendo premuto si continua a scorrere: dopo quanto, e quanto in fretta (pixel al secondo). Il controller non ripete da solo.
const HOLD: float = 0.32
const HOLD_PACE: float = 720.0

var close_button := Button.new()
var _title: String
var _note: String
var _body: String
var _seal: Array
var _sheet: KraftSheet
var _wax := Control.new()
var _mark: Texture2D
var _column := VBoxContainer.new()
var _scroll := ScrollContainer.new()
var _text := ArtInterface.label("", &"Reading")
var _foot := HBoxContainer.new()
var _held: float = 0.0


## I testi sono chiavi o frasi già pronte; [param seal] è uno di [constant SEALS]. [param note] è la riga piccola sotto il titolo.
func _init(title: String, body: String, seal: StringName = &"", note: String = "") -> void:
	super()
	_title = title
	_body = body
	_note = note
	_seal = SEALS.get(seal, SEALS[&""])


## Quello che la partita chiede di mostrare con [signal Journey.panel_opened].
static func of(title: Phrase, note: Phrase, text: Phrase, seal: StringName = &"") -> PageWindow:
	return PageWindow.new(title.text(), text.text(), seal, note.text() if note != null else "")


func _ready() -> void:
	var dusk := ColorRect.new()
	dusk.color = Color(0.07, 0.04, 0.02, 0.62)
	dusk.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dusk)
	var table: Control = ArtInterface.pin(Control.new(), Vector2(0.5, 0.5))
	add_child(table)
	var ink := Color(_seal[3] as String)
	# Un secondo foglio di sotto, storto: la pagina viene da un mucchio.
	var under := KraftSheet.new(Color(_seal[1] as String).darkened(0.16))
	under.name = "Under"
	table.add_child(under)
	_sheet = KraftSheet.new(Color(_seal[1] as String))
	table.add_child(_sheet)
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_theme_constant_override(&"separation", 10)
	_column.position = MARGIN
	_sheet.add_child(_column)
	var title: Label = _wrapped(_title, &"PageTitle", ink)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_column.add_child(title)
	if not _note.is_empty():
		var note: Label = _wrapped(_note, &"Small", ink.lerp(Color(_seal[1] as String), 0.25))
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_column.add_child(note)
	_column.add_child(Flourish.new(ink))
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_column.add_child(_scroll)
	_text.text = _body
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ArtInterface.inked(_text, ink)
	_scroll.add_child(_text)
	var gap := Control.new()
	gap.custom_minimum_size.y = 14.0
	_column.add_child(gap)
	_foot.alignment = BoxContainer.ALIGNMENT_CENTER
	_foot.add_theme_constant_override(&"separation", 14)
	_column.add_child(_foot)
	var key := InputGlyph.new(&"ui_accept", 38.0)
	key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_foot.add_child(key)
	close_button.text = "page.done"
	close_button.pressed.connect(leave)
	_foot.add_child(close_button)
	_wax.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wax.draw.connect(_draw_wax)
	_wax.visible = _seal[0] != &""
	if _wax.visible:
		var wax := Color(_seal[2] as String)
		_mark = Pictogram.texture(_seal[0] as StringName, wax.lightened(0.3), wax.darkened(0.1))
	_wax.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sheet.add_child(_wax)
	_column.minimum_size_changed.connect(_arrange, CONNECT_DEFERRED)
	_text.minimum_size_changed.connect(_arrange, CONNECT_DEFERRED)
	_arrange()
	close_button.grab_focus()
	modulate.a = 0.0
	create_tween().tween_property(self, ^"modulate:a", 1.0, 0.2)


static func _wrapped(text: String, variant: StringName, ink: Color) -> Label:
	var node: Label = ArtInterface.inked(ArtInterface.label(text, variant), ink)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node


func _arrange() -> void:
	var inner: float = WIDE - MARGIN.x * 2.0
	_column.size = Vector2(inner, 0.0)
	var rest: float = TalkWindow.others_height(_column, _scroll)
	_scroll.custom_minimum_size.y = minf(_text.get_combined_minimum_size().y + 8.0, HIGH - MARGIN.y * 2.0 - rest)
	_column.size = Vector2(inner, 0.0)
	var tall: float = maxf(LOW, _column.get_combined_minimum_size().y + MARGIN.y * 2.0)
	var box := Rect2((ArtInterface.DESIGN - Vector2(WIDE, tall)) * 0.5, Vector2(WIDE, tall))
	ArtInterface.place(_sheet, box)
	var under: Control = _sheet.get_parent().get_node(^"Under")
	ArtInterface.place(under, box)
	under.pivot_offset = box.size * 0.5
	under.rotation = deg_to_rad(1.6)
	ArtInterface.place(_wax, Rect2(WIDE - WAX * 2.0 - 34.0, tall - WAX * 2.0 - 26.0, WAX * 2.0, WAX * 2.0))


## La ceralacca: una goccia premuta con un sigillo.
func _draw_wax() -> void:
	var tone := Color(_seal[2] as String)
	var middle := Vector2(WAX, WAX)
	var blob: PackedVector2Array = []
	for i: int in 48:
		var angle: float = TAU * i / 48.0
		blob.append(Vector2.from_angle(angle) * (WAX * 0.9 + 4.0 * sin(angle * 3.0 + 0.6) + 2.6 * sin(angle * 7.0)))
	_wax.draw_colored_polygon(_moved(blob, middle + Vector2(3.0, 6.0)), Color(0.1, 0.05, 0.02, 0.35))
	_wax.draw_colored_polygon(_moved(blob, middle), tone.darkened(0.28))
	_wax.draw_colored_polygon(_moved(blob, middle - Vector2(1.5, 3.0)), tone)
	_wax.draw_circle(middle + Vector2(-1.0, -2.0), WAX * 0.68, tone.darkened(0.3), true, -1.0, true)
	_wax.draw_circle(middle + Vector2(0.0, -0.5), WAX * 0.65, tone.darkened(0.12), true, -1.0, true)
	_wax.draw_arc(middle, WAX * 0.78, PI * 1.05, PI * 1.55, 20, tone.lightened(0.35), 4.0, true)
	_wax.draw_texture_rect(_mark, Rect2(middle - Vector2(32.0, 33.0), Vector2(64.0, 64.0)), false)


static func _moved(points: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	return Transform2D(0.0, by) * points


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if _is_leaving:
		return
	if event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"ui_up"):
		_scroll.scroll_vertical += SCROLL_STEP if event.is_action(&"ui_down") else -SCROLL_STEP
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact"):
		get_viewport().set_input_as_handled()
		leave()


func _process(delta: float) -> void:
	var way: float = Input.get_axis(&"ui_up", &"ui_down")
	_held = _held + delta if absf(way) > 0.5 else 0.0
	if _held > HOLD:
		_scroll.scroll_vertical += roundi(signf(way) * HOLD_PACE * delta)


## Il filo d'inchiostro sotto il titolo, con un rombo in mezzo.
class Flourish extends Control:
	var ink: Color

	func _init(color: Color) -> void:
		ink = color
		custom_minimum_size.y = 30.0
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var middle: Vector2 = size * 0.5
		for side: float in [-1.0, 1.0]:
			draw_line(middle + Vector2(side * 22.0, 0.0), middle + Vector2(side * 210.0, 0.0), Color(ink, 0.55), 2.0, true)
			draw_circle(middle + Vector2(side * 216.0, 0.0), 3.0, Color(ink, 0.55), true, -1.0, true)
		draw_colored_polygon([middle + Vector2(0.0, -8.0), middle + Vector2(8.0, 0.0), middle + Vector2(0.0, 8.0), middle + Vector2(-8.0, 0.0)], Color(ink, 0.75))
