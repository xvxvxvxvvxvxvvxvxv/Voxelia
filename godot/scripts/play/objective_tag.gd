class_name ObjectiveTag
extends Control
## Il cartellino dell'obiettivo, accanto alla bussola, e sotto l'ora del gioco. Quando la cosa da fare è fatta ci cade sopra un timbro, e
## poi si legge quella nuova.

const PLACE := Vector2(214.0, 52.0)
const WIDTH: float = 500.0
const SHORTEST: float = 116.0
const MARGINS := Vector2(44.0, 10.0)
## Fra il capitolo e la cosa da fare.
const SPLIT: String = " · "
## Quando il testo cambia sotto il timbro, e quando il timbro se n'è andato.
const SWAP_AT: float = 0.55
const STAMP_TIME: float = 1.15
const STAMP := Color("a5301f")

var _tag := KraftSheet.new(KraftSheet.KRAFT, true)
var _lines := VBoxContainer.new()
var _chapter: Label = ArtInterface.label("", &"Small")
var _body: Label = ArtInterface.label("", &"Ink")
var _stamp := Control.new()
var _time := KraftSlip.new(Vector2(14.0, 5.0), Color("bf9560"))
var _sky := Control.new()
var _hour: Label = KraftSlip.written("", &"InkStrong", 400.0)
var _day: Label = KraftSlip.written("", &"Small", 400.0)
var _goal: Phrase
var _clock: WorldClock
var _shown_minute: int = -1
var _age: float = INF
var _pulse: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = PLACE
	_time.rotation = deg_to_rad(0.5)
	_time.visible = false
	add_child(_time)
	_sky.custom_minimum_size = Vector2(34.0, 34.0)
	_sky.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky.draw.connect(_draw_sky)
	for node: Control in [_sky, _hour, _day]:
		_time.row.add_child(node)
	_tag.rotation = deg_to_rad(-0.8)
	_tag.visible = false
	add_child(_tag)
	_lines.add_theme_constant_override(&"separation", -1)
	_lines.alignment = BoxContainer.ALIGNMENT_CENTER
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.position = MARGINS
	_tag.add_child(_lines)
	for node: Label in [_chapter, _body]:
		node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_lines.add_child(node)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_constant_override(&"line_spacing", -3)
	_body.theme_changed.connect(_fit)
	_lines.minimum_size_changed.connect(_fit)
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.visible = false
	_stamp.draw.connect(_draw_stamp)
	_tag.add_child(_stamp)


func _ready() -> void:
	_write()


## La cosa da fare adesso ([method Journey.objective]). Si può chiamare quando si vuole: si muove solo se è cambiata. Null o vuota lo toglie.
func show_goal(goal: Phrase) -> void:
	var before: String = _goal.text() if _goal != null else ""
	var now: String = goal.text() if goal != null else ""
	if now == before:
		return
	_goal = goal
	if before == "" or now == "":
		_write()
	elif _without_numbers(before) == _without_numbers(now):
		# Un conto che avanza: basta un sobbalzo.
		_pulse = 1.0
		_write()
	else:
		_age = 0.0


## L'ora del gioco. Si può chiamare a ogni fotogramma: riscrive solo quando cambia il minuto.
func show_time(clock: WorldClock) -> void:
	_clock = clock
	if clock != null and floori(clock.minutes) == _shown_minute:
		return
	_time.visible = clock != null
	if clock == null:
		_shown_minute = -1
		return
	_shown_minute = floori(clock.minutes)
	_hour.text = clock.text()
	_day.text = tr("Giorno {0}").format([clock.day()])
	_sky.queue_redraw()


## Quello che si legge in questo momento, per chi controlla.
func shown_goal() -> PackedStringArray:
	return PackedStringArray([_chapter.text, _body.text]) if _tag.visible else PackedStringArray()


func shown_time() -> String:
	return "%s %s" % [_hour.text, _day.text] if _time.visible else ""


func is_stamping() -> bool:
	return _age < STAMP_TIME


## Il posto che occupa sullo schermo, ora compresa.
func area() -> Rect2:
	var box := Rect2(position, _tag.size if _tag.visible else Vector2.ZERO)
	return box.merge(Rect2(position + _time.position, _time.size)) if _time.visible else box


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_write()
		_shown_minute = -1
		show_time(_clock)


static func _without_numbers(text: String) -> String:
	return RegEx.create_from_string("\\d+").sub(text, "#", true)


func _write() -> void:
	var text: String = _goal.text() if _goal != null else ""
	_tag.visible = text != ""
	var parts: PackedStringArray = text.split(SPLIT, true, 1)
	_chapter.text = parts[0] if parts.size() > 1 else ""
	_chapter.visible = parts.size() > 1
	_body.text = parts[-1]
	_fit()


## Il foglio cresce con il testo, ma solo in basso: più in là ci passano i fili dell'insegna ([Notices]).
func _fit() -> void:
	var wide: float = WIDTH
	_body.custom_minimum_size.x = wide - MARGINS.x - 24.0
	var tall: float = maxf(SHORTEST, _lines.get_combined_minimum_size().y + MARGINS.y * 2.0)
	_lines.size = Vector2(wide - MARGINS.x - 24.0, tall - MARGINS.y * 2.0)
	_tag.size = Vector2(wide, tall)
	_tag.pivot_offset = Vector2(20.0, tall * 0.5)
	ArtInterface.place(_stamp, Rect2(wide - 128.0, tall * 0.5 - 50.0, 100.0, 100.0))
	_stamp.pivot_offset = Vector2(50.0, 50.0)
	_time.position = Vector2(26.0, tall - 3.0) if _tag.visible else Vector2(6.0, 34.0)


func _process(delta: float) -> void:
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	if _age < STAMP_TIME:
		var before: float = _age
		_age += real
		if before < SWAP_AT and _age >= SWAP_AT:
			_pulse = 1.0
			_write()
		var hit: float = clampf(_age / 0.12, 0.0, 1.0)
		_stamp.visible = _age < STAMP_TIME
		_stamp.scale = Vector2.ONE * lerpf(2.2, 1.0, hit * hit)
		_stamp.modulate.a = hit * clampf((STAMP_TIME - _age) / 0.4, 0.0, 1.0)
		# Il colpo si sente sul cartellino.
		_tag.position.y = 7.0 * exp(-maxf(0.0, _age - 0.12) * 16.0) if _age > 0.12 else 0.0
	_pulse = move_toward(_pulse, 0.0, real * 4.0)
	_tag.rotation = deg_to_rad(-0.8 + sin(_pulse * TAU) * 1.1)


func _draw_stamp() -> void:
	var middle := Vector2(50.0, 50.0)
	_stamp.draw_circle(middle, 44.0, Color(STAMP, 0.85), false, 6.0, true)
	_stamp.draw_circle(middle, 35.0, Color(STAMP, 0.7), false, 2.0, true)
	_stamp.draw_polyline([middle + Vector2(-18.0, 2.0), middle + Vector2(-5.0, 16.0), middle + Vector2(20.0, -15.0)], Color(STAMP, 0.9), 9.0, true)


## Un oblò: il colore del cielo a quest'ora, e il sole o la luna al loro posto.
func _draw_sky() -> void:
	if _clock == null:
		return
	var middle: Vector2 = _sky.size * 0.5
	_sky.draw_circle(middle, 17.0, Color("6b4530"), true, -1.0, true)
	_sky.draw_circle(middle, 14.0, _clock.sky(), true, -1.0, true)
	var is_sun: bool = _clock.is_sun_up()
	var along: float = clampf(_clock.sun_path() if is_sun else _clock.moon_path(), 0.0, 1.0)
	var at: Vector2 = middle + Vector2(lerpf(-7.0, 7.0, along), 4.0 - sin(along * PI) * 8.0)
	_sky.draw_circle(at, 5.5, Color("ffd257") if is_sun else Color("f3eee2"), true, -1.0, true)
	if not is_sun:
		_sky.draw_circle(at + Vector2(2.5, -1.5), 4.5, _clock.sky(), true, -1.0, true)
