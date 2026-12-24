class_name Iris
extends CanvasLayer
## L'iride che si chiude sull'eroe quando passa una porta e si riapre dall'altra parte. Tempi dell'originale (77_scene.js).

const CLOSE: float = 0.33
const REST: float = 0.09
const OPEN: float = 0.52
## Oltre questo raggio non si vede più niente dell'iride, da qualunque punto parta.
const WIDEST: float = 2.4
## Il raggio da cui comincia a chiudersi: da più lontano il primo tratto non si vedrebbe.
const START: float = 1.1

var is_shut: bool = false
var _shade := ColorRect.new()
var _paint := ShaderMaterial.new()
var _words := VBoxContainer.new()
var _title := ArtInterface.label("", &"Title")
var _text := ArtInterface.label("", &"PlainLight")
var _tween: Tween


func _init() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_paint.shader = load("res://shaders/ui/iris.gdshader")
	_shade.material = _paint
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_shade.visible = false
	add_child(_shade)
	_words.set_anchors_preset(Control.PRESET_FULL_RECT)
	_words.alignment = BoxContainer.ALIGNMENT_CENTER
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.modulate.a = 0.0
	for line: Label in [_title, _text]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_words.add_child(line)
	add_child(_words)


func _ready() -> void:
	_words.theme = ThemeScaler.scaled(WorkshopTheme.make(), Settings.current.text_scale)


## Chiude su [param at], in punti dello schermo. Si aspetta con [code]await[/code].
func close(at: Vector2, seconds: float = CLOSE) -> void:
	_aim(at)
	_shade.visible = true
	await _move(START, 0.0, seconds, Tween.EASE_IN)
	is_shut = true


func open(at: Vector2, seconds: float = OPEN) -> void:
	_aim(at)
	_words.modulate.a = 0.0
	await _move(0.0, START, seconds, Tween.EASE_IN_OUT)
	_paint.set_shader_parameter(&"radius", WIDEST)
	_shade.visible = false
	is_shut = false


## Tutto scuro subito: per cominciare da una schermata nera.
func shut() -> void:
	is_shut = true
	_shade.visible = true
	_paint.set_shader_parameter(&"radius", 0.0)


## Due righe sul buio, e quanto restano.
func tell(title: String, text: String, seconds: float) -> void:
	_title.text = title
	_text.text = text
	var fade: Tween = create_tween().set_ignore_time_scale()
	fade.tween_property(_words, ^"modulate:a", 1.0, 0.3)
	fade.tween_interval(seconds)
	fade.tween_property(_words, ^"modulate:a", 0.0, 0.25)
	await fade.finished


func _aim(at: Vector2) -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	_paint.set_shader_parameter(&"screen", size)
	_paint.set_shader_parameter(&"middle", (at / size).clamp(Vector2.ZERO, Vector2.ONE))


func _move(from: float, to: float, seconds: float, ease_kind: Tween.EaseType) -> void:
	if _tween != null:
		_tween.kill()
	_paint.set_shader_parameter(&"radius", from)
	_tween = create_tween().set_ignore_time_scale()
	_tween.tween_method(func(radius: float) -> void: _paint.set_shader_parameter(&"radius", radius), from, to, seconds).set_trans(Tween.TRANS_CUBIC).set_ease(ease_kind)
	await _tween.finished
