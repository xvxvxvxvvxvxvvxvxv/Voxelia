class_name ReadingScroll
extends ScrollContainer
## Un testo che, se non ci sta, si scorre: con la rotella, con la levetta destra, o andandoci sopra e usando su e giù. Se ci sta tutto non
## prende il focus, così le frecce non si fermano su niente.

const STEP: int = 90
const SPEED: float = 1100.0

var _owed: float = 0.0


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	draw_focus_border = true
	focus_mode = Control.FOCUS_NONE


func _ready() -> void:
	get_v_scroll_bar().changed.connect(_refresh, CONNECT_DEFERRED)
	_refresh()


func is_long() -> bool:
	var bar: VScrollBar = get_v_scroll_bar()
	return bar.max_value > bar.page + 1.0


func _refresh() -> void:
	focus_mode = Control.FOCUS_ALL if is_long() else Control.FOCUS_NONE


func _gui_input(event: InputEvent) -> void:
	if not has_focus():
		return
	var bar: VScrollBar = get_v_scroll_bar()
	for turn: Array in [[&"ui_down", 1], [&"ui_up", -1]]:
		if event.is_action_pressed(turn[0] as StringName, true):
			var is_end: bool = scroll_vertical <= 0 if turn[1] == -1 else bar.value >= bar.max_value - bar.page - 1.0
			if not is_end:
				scroll_vertical += STEP * (turn[1] as int)
				accept_event()


func _process(delta: float) -> void:
	var pull: float = Input.get_axis(&"camera_up", &"camera_down")
	if absf(pull) < 0.2 or not is_long() or not is_visible_in_tree():
		_owed = 0.0
		return
	_owed += pull * SPEED * delta / maxf(Engine.time_scale, 0.001)
	scroll_vertical += int(_owed)
	_owed -= int(_owed)
