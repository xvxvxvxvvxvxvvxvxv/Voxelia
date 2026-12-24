class_name Notices
extends Control
## Quello che il gioco dice mentre si gioca: cartellini in basso a destra, un'insegna che scende dall'alto per le cose grandi, il tasto da
## premere in basso al centro, un timbro quando si salva. I testi arrivano già nella lingua di chi gioca.

const MOST_CARDS: int = 4
const CARD_WIDTH: float = 430.0
const EDGE: float = 28.0
const CARD_GAP: float = 10.0
## Da dove salgono i cartellini: sotto c'è il posto del timbro.
const CARDS_FROM: float = 984.0
## Più su di così c'è la mappa: i cartellini più vecchi se ne vanno prima.
const CARDS_UP_TO: float = 330.0
## Quanto resta un cartellino: un tempo fisso più quello che serve a leggerlo.
const CARD_TIME: float = 2.4
const PER_LETTER: float = 0.045
const SIGN_TIME: float = 2.2
const SIGN_TOP: float = 176.0
## Con le scritte grandi il cartellino dell'obiettivo è più alto: l'insegna si ferma sotto.
const SIGN_LOWER: float = 250.0
## I fili pendono qui dal centro, non più in fuori: passerebbero davanti al cartellino dell'obiettivo.
const THREADS: float = 236.0
const SIGN_NARROWEST: float = 560.0
const SIGN_WIDEST: float = 760.0
const PROMPT_LINE: float = 842.0
const STAMP_TIME: float = 1.5

## Vero mentre c'è una finestra aperta: le insegne aspettano e il tasto da premere non si vede. I cartellini continuano.
var is_held: bool = false:
	set(value):
		is_held = value
		_prompt.visible = not value and _prompt_text != ""


class Card extends KraftSlip:
	var text: String
	var count: int = 1
	var left: float
	var slot: float = -1.0
	## Quanto è fuori dallo schermo: 1 tutto, 0 al suo posto.
	var out: float = 1.0
	var bump: float = 0.0
	var _label: Label
	var _times: Label

	func _init(what: String) -> void:
		super(Vector2(20.0, 11.0), KraftSheet.KRAFT, true)
		_label = KraftSlip.written("", &"Ink", CARD_WIDTH)
		_times = KraftSlip.written("", &"InkStrong", CARD_WIDTH)
		_times.add_theme_color_override(&"font_color", Color("a5301f"))
		row.add_child(_label)
		row.add_child(_times)
		retell(what)

	func retell(what: String) -> void:
		text = what
		left = CARD_TIME + what.length() * PER_LETTER
		_label.text = what
		if is_inside_tree():
			KraftSlip.fold(_label, CARD_WIDTH)
		_times.text = "×%d" % count
		_times.visible = count > 1
		bump = 1.0


## Un'insegna di betulla appesa a due fili rossi: cala, dondola, risale.
class HungSign extends Control:
	var age: float = 0.0
	var lasts: float
	var plank := WoodPlank.new()
	var lines := VBoxContainer.new()
	var _title: Label
	var _text: Label
	var _rest: float = SIGN_TOP

	func _init(title: String, text: String) -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		lasts = SIGN_TIME + (title.length() + text.length()) * PER_LETTER
		_title = KraftSlip.written(title, &"PageTitle", SIGN_WIDEST)
		_text = KraftSlip.written(text, &"Ink", SIGN_WIDEST)
		_text.visible = text != ""
		add_child(plank)
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.add_theme_constant_override(&"separation", 0)
		plank.add_child(lines)
		for node: Label in [_title, _text]:
			node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			node.add_theme_constant_override(&"line_spacing", -4)
			lines.add_child(node)
		lines.minimum_size_changed.connect(_fit)

	func _ready() -> void:
		_fit()

	func _fit() -> void:
		var needed: Vector2 = lines.get_combined_minimum_size()
		var wide: float = maxf(SIGN_NARROWEST, needed.x + 96.0)
		_rest = SIGN_TOP + maxf(0.0, _text.get_theme_font_size(&"font_size") / 26.0 - 1.0) * SIGN_LOWER
		plank.size = Vector2(wide, needed.y + 44.0)
		plank.position.x = -wide * 0.5
		ArtInterface.place(lines, Rect2(48.0, 20.0, wide - 96.0, needed.y))

	func step(delta: float) -> bool:
		age += delta
		var falling: float = clampf(age / 0.34, 0.0, 1.0)
		var rising: float = clampf((age - 0.34 - lasts) / 0.3, 0.0, 1.0)
		# Cala oltre il suo posto e ci torna con un piccolo rimbalzo.
		var drop: float = 1.0 - pow(1.0 - falling, 3.0) + 0.09 * sin(minf(age, 3.0) * 13.0) * exp(-age * 4.5) * falling
		plank.position.y = lerpf(-plank.size.y - 40.0, _rest, drop - rising * rising)
		rotation = sin(age * 5.2) * exp(-age * 1.7) * 0.02
		queue_redraw()
		return rising >= 1.0

	func _draw() -> void:
		for side: float in [-1.0, 1.0]:
			var x: float = side * minf(plank.size.x * 0.5 - 30.0, THREADS)
			var knot := Vector2(x, plank.position.y + 16.0)
			draw_line(Vector2(x, -60.0) + Vector2(2.0, 0.0), knot + Vector2(2.0, 0.0), Color(0.2, 0.05, 0.03, 0.45), 6.0, true)
			draw_line(Vector2(x, -60.0), knot, Color("e0452f"), 3.0, true)
			_pin(knot)

	func _pin(at: Vector2) -> void:
		draw_circle(at, 8.0, Color("5b3a12"), true, -1.0, true)
		draw_circle(at, 6.0, WorkshopCraft.BRASS, true, -1.0, true)
		draw_circle(at - Vector2(2.0, 2.0), 2.0, Color("fff0c0"), true, -1.0, true)


var _cards: Array[Card] = []
var _waiting: Array[PackedStringArray] = []
var _sign: HungSign
var _prompt := KraftSlip.new(Vector2(18.0, 9.0))
var _prompt_text: String = ""
var _prompt_glyph := InputGlyph.new(&"interact", 40.0)
var _prompt_label: Label = KraftSlip.written("", &"InkStrong", 620.0)
var _stamp := Control.new()
var _stamp_age: float = INF
var _low: Control = ArtInterface.pin(Control.new(), Vector2(1.0, 1.0))
var _high: Control = ArtInterface.pin(Control.new(), Vector2(0.5, 0.0))
var _middle: Control = ArtInterface.pin(Control.new(), Vector2(0.5, 1.0))


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for corner: Control in [_middle, _low, _high]:
		add_child(corner)
	_prompt.visible = false
	_prompt_glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_prompt.row.add_child(_prompt_glyph)
	_prompt.row.add_child(_prompt_label)
	_prompt.resized.connect(_centre_prompt)
	_middle.add_child(_prompt)
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.visible = false
	_stamp.draw.connect(_draw_stamp)
	ArtInterface.place(_stamp, Rect2(ArtInterface.DESIGN - Vector2(EDGE + 56.0, EDGE + 56.0), Vector2(56.0, 56.0)))
	_stamp.pivot_offset = _stamp.size * 0.5
	_low.add_child(_stamp)


# ---------------------------------------------------------------- che cosa si può dire
## Un cartellino. Lo stesso testo detto ancora si conta («×3»); un conto che avanza («3/6») aggiorna il suo.
func tell(text: String) -> void:
	if text.strip_edges() == "":
		return
	for card: Card in _cards:
		if card.text == text:
			card.count += 1
			card.retell(text)
			return
		if _is_same_count(card.text, text):
			card.count = 1
			card.retell(text)
			return
	if _cards.size() >= MOST_CARDS:
		_drop(_cards[0])
	var card := Card.new(text)
	_cards.append(card)
	_low.add_child(card)


## Una cosa grande: un capitolo, un livello, una zona. Una alla volta: le altre aspettano.
func announce(title: String, text: String) -> void:
	_waiting.append(PackedStringArray([title, text]))


## Che cosa succede premendo un tasto, vicino a qualcosa. Un testo vuoto lo toglie.
func prompt(text: String, action: StringName = &"interact") -> void:
	if text == _prompt_text and action == _prompt_glyph.action:
		return
	_prompt_text = text
	_prompt.visible = text != "" and not is_held
	if text == "":
		return
	_prompt_glyph.action = action
	_prompt_label.text = text
	if is_inside_tree():
		KraftSlip.fold(_prompt_label, 620.0)


## La partita è salvata: un timbro piccolo in un angolo.
func save_mark() -> void:
	_stamp_age = 0.0


# ---------------------------------------------------------------- che cosa si vede, per chi controlla
func shown() -> PackedStringArray:
	var texts: PackedStringArray = []
	for card: Card in _cards:
		texts.append(card.text if card.count == 1 else "%s ×%d" % [card.text, card.count])
	return texts


## Il titolo dell'insegna in vista, vuoto se non ce n'è.
func announced() -> String:
	return _sign._title.text if _sign != null else ""


func prompted() -> String:
	return _prompt_text if _prompt.visible else ""


func is_stamping() -> bool:
	return _stamp.visible


# ---------------------------------------------------------------- il movimento
func _process(delta: float) -> void:
	# Il tempo vero: un colpo forte rallenta il mondo, non le scritte.
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	_move_cards(real)
	_move_sign(real)
	_stamp_age += real
	_stamp.visible = _stamp_age < STAMP_TIME
	if _stamp.visible:
		var hit: float = clampf(_stamp_age / 0.13, 0.0, 1.0)
		_stamp.scale = Vector2.ONE * lerpf(1.9, 1.0, hit * hit)
		_stamp.modulate.a = hit * clampf((STAMP_TIME - _stamp_age) / 0.35, 0.0, 1.0)


func _move_cards(delta: float) -> void:
	var floor_y: float = CARDS_FROM
	for i: int in range(_cards.size() - 1, -1, -1):
		var card: Card = _cards[i]
		card.left -= delta
		card.out = move_toward(card.out, 1.0 if card.left <= 0.0 else 0.0, delta * 5.5)
		if card.left <= 0.0 and card.out >= 1.0:
			_drop(card)
			continue
		floor_y -= card.size.y
		if floor_y < CARDS_UP_TO and i < _cards.size() - 1:
			_drop(card)
			continue
		card.slot = floor_y if card.slot < 0.0 else lerpf(card.slot, floor_y, 1.0 - exp(-14.0 * delta))
		card.bump = move_toward(card.bump, 0.0, delta * 5.0)
		var away: float = card.out * card.out
		card.position = Vector2(ArtInterface.DESIGN.x - EDGE - card.size.x + away * (card.size.x + 60.0) - sin(card.bump * PI) * 10.0, card.slot)
		card.rotation = away * 0.05
		floor_y -= CARD_GAP


func _move_sign(delta: float) -> void:
	if _sign == null and not _waiting.is_empty() and not is_held:
		var next: PackedStringArray = _waiting.pop_front()
		_sign = HungSign.new(next[0], next[1])
		_sign.position.x = ArtInterface.DESIGN.x * 0.5
		_high.add_child(_sign)
	if _sign != null:
		_sign.visible = not is_held
		if not is_held and _sign.step(delta):
			_sign.queue_free()
			_sign = null


func _drop(card: Card) -> void:
	_cards.erase(card)
	card.queue_free()


func _centre_prompt() -> void:
	_prompt.position = Vector2((ArtInterface.DESIGN.x - _prompt.size.x) * 0.5, PROMPT_LINE - _prompt.size.y * 0.5)


## «Goblin: 2/6» e «Goblin: 3/6» sono la stessa riga che cresce.
static func _is_same_count(before: String, now: String) -> bool:
	var count := RegEx.create_from_string("\\d+/(?=\\d)")
	return count.search(now) != null and count.sub(before, "#", true) == count.sub(now, "#", true)


func _draw_stamp() -> void:
	var middle: Vector2 = _stamp.size * 0.5
	_stamp.draw_circle(middle + Vector2(1.0, 4.0), 27.0, Color(0.08, 0.04, 0.02, 0.45), true, -1.0, true)
	_stamp.draw_circle(middle, 27.0, KraftSheet.KRAFT, true, -1.0, true)
	_stamp.draw_circle(middle, 22.0, Color("a5301f"), false, 3.0, true)
	_stamp.draw_texture_rect(_seal(), Rect2(middle - Vector2(16.0, 16.0), Vector2(32.0, 32.0)), false)


static func _seal() -> Texture2D:
	return Pictogram.texture(&"book", Color("a5301f"), Color("d98a6a"))
