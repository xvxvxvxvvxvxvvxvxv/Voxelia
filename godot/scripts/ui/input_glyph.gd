class_name InputGlyph
extends Control
## Il tasto di un'azione, disegnato come sul dispositivo in uso: tasto della tastiera, mouse o pulsante del controller.
## I colori vengono dal tema (tipo «InputGlyph»: cap, edge, letter).

const GROUP: StringName = &"input_glyphs"
const PAD_LETTERS: Dictionary[int, String] = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_BACK: "⧉", JOY_BUTTON_START: "≡",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_LEFT_STICK: "L", JOY_BUTTON_RIGHT_STICK: "R",
}
const PAD_AXES: Dictionary[int, String] = {
	JOY_AXIS_LEFT_X: "L", JOY_AXIS_LEFT_Y: "L", JOY_AXIS_RIGHT_X: "R", JOY_AXIS_RIGHT_Y: "R", JOY_AXIS_TRIGGER_LEFT: "LT", JOY_AXIS_TRIGGER_RIGHT: "RT",
}
const PAD_ARROWS: Dictionary[int, Vector2] = {
	JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN, JOY_BUTTON_DPAD_LEFT: Vector2.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT,
}

## I nomi che il motore scrive per esteso, come sono stampati sui tasti.
const SHORT: Dictionary[Key, String] = {KEY_ESCAPE: "Esc", KEY_PAGEUP: "PgUp", KEY_PAGEDOWN: "PgDn"}

@export var action: StringName = &"attack":
	set(value):
		action = value
		refresh()
## Per le pagine che elencano azioni diverse da un dispositivo all'altro: si vede solo su quello. Meno uno: su tutti.
var only_on: int = -1:
	set(value):
		only_on = value
		refresh()
@export var height: float = 34.0:
	set(value):
		height = value
		refresh()

## Dove sta il centro del tasto. I tasti hanno larghezze diverse: senza, cambiando dispositivo si sposterebbero.
var _middle := Vector2.INF


func _init(for_action: StringName = &"attack", tall: float = 34.0) -> void:
	action = for_action
	height = tall
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group(GROUP)


func _ready() -> void:
	refresh()


## Tiene il tasto centrato lì, qualunque cosa ci sia scritto.
func center_on(point: Vector2) -> void:
	_middle = point
	refresh()


func refresh() -> void:
	var wide: float = height
	var label: String = label_of(action, InputDevice.current)
	if label.length() > 1:
		wide = maxf(height, _font().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, _letter_size()).x + height * 0.6)
	custom_minimum_size = Vector2(wide, height)
	if _middle.is_finite():
		position = _middle - custom_minimum_size * 0.5
	visible = InputDevice.current != InputDevice.Kind.TOUCH and only_on in [-1, int(InputDevice.current)]
	queue_redraw()


## Quello che c'è scritto sul tasto. Vuoto per il mouse, per la croce del controller e per il touch.
static func label_of(for_action: StringName, kind: InputDevice.Kind) -> String:
	var event: InputEvent = _event_of(for_action, kind)
	var key := event as InputEventKey
	if key != null:
		var code: Key = key.keycode if key.keycode != KEY_NONE else _on_this_keyboard(key.physical_keycode)
		return SHORT.get(code, OS.get_keycode_string(code))
	var button := event as InputEventJoypadButton
	if button != null:
		return PAD_LETTERS.get(button.button_index, "")
	var motion := event as InputEventJoypadMotion
	if motion != null:
		return PAD_AXES.get(motion.axis, "")
	return ""


## La lettera stampata su quel tasto nella tastiera di chi gioca (AZERTY, QWERTZ…).
static func _on_this_keyboard(physical: Key) -> Key:
	if DisplayServer.get_name() == "headless":
		return physical
	return DisplayServer.keyboard_get_label_from_physical(physical)


static func _event_of(for_action: StringName, kind: InputDevice.Kind) -> InputEvent:
	if not InputMap.has_action(for_action) or kind == InputDevice.Kind.TOUCH:
		return null
	for event: InputEvent in InputMap.action_get_events(for_action):
		var pad: bool = event is InputEventJoypadButton or event is InputEventJoypadMotion
		if pad == (kind == InputDevice.Kind.GAMEPAD):
			return event
	return null


func _font() -> Font:
	return get_theme_font(&"font", &"InputGlyph")


func _letter_size() -> int:
	return roundi(height * 0.62)


func _draw() -> void:
	var cap: Color = get_theme_color(&"cap", &"InputGlyph")
	var edge: Color = get_theme_color(&"edge", &"InputGlyph")
	var letter: Color = get_theme_color(&"letter", &"InputGlyph")
	var event: InputEvent = _event_of(action, InputDevice.current)
	var mouse := event as InputEventMouseButton
	var button := event as InputEventJoypadButton
	if mouse != null:
		_draw_mouse(mouse.button_index, cap, edge, letter)
		return
	if button != null and button.button_index in PAD_ARROWS:
		_draw_cross(PAD_ARROWS[button.button_index], cap, edge, letter)
		return
	var box := Rect2(Vector2.ZERO, custom_minimum_size)
	var motion := event as InputEventJoypadMotion
	var is_stick: bool = motion != null and motion.axis <= JOY_AXIS_RIGHT_Y
	if is_stick:
		_draw_stick(cap, edge)
	elif button != null and size.x <= height * 1.1:
		draw_circle(box.get_center(), height * 0.5, edge, true, -1.0, true)
		draw_circle(box.get_center(), height * 0.5 - 2.0, cap, true, -1.0, true)
	else:
		_draw_cap(box, cap, edge)
	var label: String = label_of(action, InputDevice.current)
	var font: Font = _font()
	var wide: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, _letter_size()).x
	var line: float = box.size.y * 0.5 + (font.get_ascent(_letter_size()) - font.get_descent(_letter_size())) * 0.5 - height * 0.03
	draw_string(font, Vector2((box.size.x - wide) * 0.5, line), label, HORIZONTAL_ALIGNMENT_LEFT, -1, _letter_size(), letter)


## Una levetta vista da sopra: il fungo in mezzo alla sua corsa, con le quattro direzioni.
func _draw_stick(cap: Color, edge: Color) -> void:
	var center: Vector2 = custom_minimum_size * 0.5
	draw_circle(center, height * 0.5, edge, true, -1.0, true)
	draw_circle(center, height * 0.36, cap, true, -1.0, true)
	for turn: int in 4:
		var out: Vector2 = Vector2.UP.rotated(turn * PI * 0.5)
		var across: Vector2 = out.orthogonal() * height * 0.07
		draw_colored_polygon([center + out * height * 0.48, center + out * height * 0.4 + across, center + out * height * 0.4 - across], cap)


## Un tasto visto di fronte: il cappuccio e, sotto, lo spessore.
func _draw_cap(box: Rect2, cap: Color, edge: Color) -> void:
	var shape := StyleBoxFlat.new()
	shape.bg_color = edge
	shape.set_corner_radius_all(roundi(height * 0.2))
	draw_style_box(shape, box)
	shape = shape.duplicate()
	shape.bg_color = cap
	draw_style_box(shape, Rect2(box.position + Vector2(2.0, 1.0), box.size - Vector2(4.0, 1.0 + height * 0.14)))


func _draw_mouse(pressed: MouseButton, cap: Color, edge: Color, letter: Color) -> void:
	var wide: float = height * 0.66
	var box := Rect2((custom_minimum_size.x - wide) * 0.5, 0.0, wide, height)
	var shape := StyleBoxFlat.new()
	shape.bg_color = cap
	shape.border_color = edge
	shape.set_border_width_all(2)
	shape.set_corner_radius_all(roundi(wide * 0.5))
	draw_style_box(shape, box)
	var half := StyleBoxFlat.new()
	half.bg_color = letter
	if pressed in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_MIDDLE]:
		# La rotella: una barretta fra i due pulsanti, che restano chiari.
		half.set_corner_radius_all(roundi(wide * 0.1))
		draw_style_box(half, Rect2(box.position + Vector2(wide * 0.38, height * 0.1), Vector2(wide * 0.24, height * 0.3)))
		return
	var left: bool = pressed == MOUSE_BUTTON_LEFT
	if left:
		half.corner_radius_top_left = roundi(wide * 0.5)
	else:
		half.corner_radius_top_right = roundi(wide * 0.5)
	draw_style_box(half, Rect2(box.position + Vector2(2.0 if left else wide * 0.5, 2.0), Vector2(wide * 0.5 - 2.0, height * 0.42)))
	draw_line(box.position + Vector2(wide * 0.5, 1.0), box.position + Vector2(wide * 0.5, height * 0.44), edge, 2.0)
	draw_line(box.position + Vector2(1.0, height * 0.44), box.position + Vector2(wide - 1.0, height * 0.44), edge, 2.0)


func _draw_cross(pressed: Vector2, cap: Color, edge: Color, letter: Color) -> void:
	var center: Vector2 = custom_minimum_size * 0.5
	draw_circle(center, height * 0.5, edge, true, -1.0, true)
	draw_circle(center, height * 0.5 - 2.0, cap, true, -1.0, true)
	var arm: float = height * 0.22
	var long: float = height * 0.66
	var faint: Color = cap.lerp(letter, 0.35)
	draw_rect(Rect2(center.x - arm * 0.5, center.y - long * 0.5, arm, long), faint)
	draw_rect(Rect2(center.x - long * 0.5, center.y - arm * 0.5, long, arm), faint)
	draw_rect(Rect2(center + pressed * (long - arm) * 0.5 - Vector2.ONE * arm * 0.5, Vector2.ONE * arm).expand(center), letter)
