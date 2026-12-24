class_name Speech
extends Control
## Le parole di chi vive nel mondo: un cartellino di carta sopra la testa, che segue chi parla e se ne va da solo.

const SECONDS: float = 3.2
const FADE: float = 0.35
const WIDEST: float = 420.0


class Line extends RefCounted:
	var box: PanelContainer
	## Dice dov'è la testa di chi parla: può camminare.
	var above: Callable
	var who: Variant
	var age: float = 0.0
	var life: float = SECONDS


var camera: Camera3D
var _lines: Array[Line] = []


func _init(view: Camera3D) -> void:
	camera = view
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## [param who] è chi parla: una frase nuova prende il posto della sua di prima. [param above] restituisce il punto sopra la testa.
func say(who: Variant, text: String, above: Callable, seconds: float = SECONDS) -> void:
	hush(who)
	var line := Line.new()
	line.who = who
	line.above = above
	line.life = seconds
	line.box = PanelContainer.new()
	line.box.theme_type_variation = &"SpeechTag"
	line.box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.theme_type_variation = &"Small"
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.box.add_child(label)
	add_child(line.box)
	if label.get_minimum_size().x > WIDEST:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = WIDEST
	line.box.reset_size()
	_lines.append(line)
	_place(line)


func hush(who: Variant) -> void:
	for line: Line in _lines.duplicate():
		if is_same(line.who, who):
			_drop(line)


func hush_all() -> void:
	for line: Line in _lines.duplicate():
		_drop(line)


func texts() -> PackedStringArray:
	return PackedStringArray(_lines.map(func(line: Line) -> String: return (line.box.get_child(0) as Label).text))


func _drop(line: Line) -> void:
	line.box.queue_free()
	_lines.erase(line)


func _process(delta: float) -> void:
	for line: Line in _lines.duplicate():
		line.age += delta
		if line.age >= line.life:
			_drop(line)
		else:
			_place(line)


func _place(line: Line) -> void:
	var at: Vector3 = line.above.call()
	line.box.visible = not camera.is_position_behind(at)
	if not line.box.visible:
		return
	var ratio: Vector2 = get_viewport().get_visible_rect().size / size if size.x > 0.0 else Vector2.ONE
	var rise: float = 10.0 * (1.0 - minf(1.0, line.age / 0.18))
	line.box.position = (camera.unproject_position(at) / ratio - Vector2(line.box.size.x * 0.5, line.box.size.y - rise)).round()
	line.box.modulate.a = minf(1.0, minf(line.age / 0.12, (line.life - line.age) / FADE))
