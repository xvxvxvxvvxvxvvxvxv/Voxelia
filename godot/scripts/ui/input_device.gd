class_name InputDevice
extends Node
## Tiene d'occhio il dispositivo che si sta usando, per mostrare i tasti giusti.

signal changed(kind: Kind)

enum Kind { KEYBOARD, GAMEPAD, TOUCH }

## Sotto questa spinta una levetta non conta: anche ferma balla un poco.
const STICK_THRESHOLD: float = 0.4

static var current: Kind = Kind.KEYBOARD


static func kind_of(event: InputEvent, before: Kind) -> Kind:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return Kind.TOUCH
	if event is InputEventJoypadButton:
		return Kind.GAMEPAD
	var stick := event as InputEventJoypadMotion
	if stick != null:
		return Kind.GAMEPAD if absf(stick.axis_value) > STICK_THRESHOLD else before
	if event is InputEventKey or event is InputEventMouse:
		return Kind.KEYBOARD
	return before


func _input(event: InputEvent) -> void:
	var now: Kind = kind_of(event, current)
	if now != current:
		current = now
		changed.emit(now)
		get_tree().call_group(InputGlyph.GROUP, &"refresh")
