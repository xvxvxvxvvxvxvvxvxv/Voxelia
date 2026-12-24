class_name Floaters
extends Control
## I numeri e le parole che salgono dai colpi. Le misure del testo sono varianti del tema, così crescono con l'impostazione del giocatore.

const LIFE: float = 1.0
const RISE: float = 62.0
## Una parola già sullo schermo da meno di così non si ripete: due parate insieme sono una parata.
const SAME_WORD: float = 0.7
const TONES: Dictionary[StringName, Color] = {
	&"foe": Color("ffffff"), &"critical": Color("ffd84a"), &"hero": Color("ff7a66"), &"heal": Color("8fe07a"), &"dodge": Color("9be6ff"), &"perfect": Color("ffe28a"),
	&"parry": Color("d8e0ff"), &"state": Color("e6c794"),
}


class Floater extends RefCounted:
	var label: Label
	var at: Vector3
	var age: float = 0.0
	var side: float = 0.0
	var is_big: bool = false
	## Di quanto parte più in alto, per non coprire chi c'era già.
	var lift: float = 0.0


var camera: Camera3D
var _live: Array[Floater] = []
var _count: int = 0


func _init(view: Camera3D) -> void:
	camera = view
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func say(text: String, at: Vector3, tone: StringName, is_big: bool = false) -> void:
	var is_number: bool = text.is_valid_int()
	if not is_number and _live.any(func(one: Floater) -> bool: return one.label.text == text and one.age < SAME_WORD):
		return
	var made := Floater.new()
	made.label = Label.new()
	made.label.text = text
	made.label.theme_type_variation = &"HitStrong" if is_big else (&"Hit" if is_number or text.begins_with("+") else &"HitWord")
	made.label.add_theme_color_override(&"font_color", TONES[tone])
	made.label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	made.at = at
	made.is_big = is_big
	# Colpi vicini nel tempo si aprono a ventaglio, così i numeri non si coprono.
	made.side = [0.0, 34.0, -34.0, 62.0, -62.0][_count % 5]
	_count += 1
	add_child(made.label)
	made.label.reset_size()
	_place(made)
	# Se il posto è occupato da un numero appena nato, si sale di un gradino.
	for tries: int in 5:
		var mine := Rect2(made.label.position, made.label.size).grow(-6.0)
		if not _live.any(func(one: Floater) -> bool: return one.age < 0.45 and one.label.visible and Rect2(one.label.position, one.label.size).intersects(mine)):
			break
		made.lift += made.label.size.y * 0.72
		_place(made)
	_live.append(made)


func texts() -> PackedStringArray:
	return PackedStringArray(_live.map(func(one: Floater) -> String: return one.label.text))


func _process(delta: float) -> void:
	# Durante il fermo immagine il numero deve comparire lo stesso: conta il tempo vero.
	var real: float = minf(delta / maxf(Engine.time_scale, 0.001), 0.1)
	for one: Floater in _live.duplicate():
		one.age += real
		if one.age >= LIFE:
			one.label.queue_free()
			_live.erase(one)
			continue
		_place(one)


func _place(one: Floater) -> void:
	var hidden: bool = camera.is_position_behind(one.at)
	one.label.visible = not hidden
	if hidden:
		return
	var ratio: Vector2 = get_viewport().get_visible_rect().size / size if size.x > 0.0 else Vector2.ONE
	var place: Vector2 = camera.unproject_position(one.at) / ratio
	var pop: float = 1.0 + (0.5 if one.is_big else 0.28) * maxf(0.0, 1.0 - one.age / 0.12)
	one.label.scale = Vector2.ONE * pop
	one.label.pivot_offset = one.label.size * 0.5
	one.label.position = place - one.label.size * 0.5 + Vector2(one.side * minf(1.0, one.age * 6.0), -one.lift - RISE * (1.0 - pow(1.0 - one.age / LIFE, 2.0)))
	one.label.modulate.a = 1.0 if one.age < 0.5 else 1.0 - (one.age - 0.5) / 0.5
