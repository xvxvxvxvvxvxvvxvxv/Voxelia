class_name WindowStack
extends Control
## Le finestre aperte sopra il gioco, una davanti all'altra: si vede e risponde solo l'ultima. Chiudendola, il focus torna a chi l'aveva.

## Vero quando si apre la prima, falso quando si chiude l'ultima.
signal changed(is_open: bool)

var _windows: Array[GameWindow] = []
## Chi aveva il focus quando si è aperta ognuna: il numero, perché nel frattempo può sparire.
var _openers: Array[int] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_open() -> bool:
	return not _windows.is_empty()


func top() -> GameWindow:
	return _windows.back() if is_open() else null


func open(window: GameWindow) -> void:
	var here: Control = get_viewport().gui_get_focus_owner()
	_openers.append(here.get_instance_id() if here != null else 0)
	if is_open():
		_rest(top(), true)
	_windows.append(window)
	window.closed.connect(_on_closed.bind(window))
	add_child(window)
	if _windows.size() == 1:
		changed.emit(true)


func close_all() -> void:
	while is_open():
		top().leave()


func _on_closed(window: GameWindow) -> void:
	var place: int = _windows.find(window)
	var was_top: bool = place == _windows.size() - 1
	var opener := instance_from_id(_openers[place]) as Control
	_windows.remove_at(place)
	_openers.remove_at(place)
	window.hide()
	window.process_mode = Node.PROCESS_MODE_DISABLED
	window.queue_free()
	if not was_top:
		return
	if is_open():
		_rest(top(), false)
	if opener != null and opener.is_visible_in_tree():
		opener.grab_focus()
	if not is_open():
		changed.emit(false)


## Quella dietro non si vede e non risponde ai tasti.
static func _rest(window: GameWindow, is_resting: bool) -> void:
	window.visible = not is_resting
	window.process_mode = Node.PROCESS_MODE_DISABLED if is_resting else Node.PROCESS_MODE_INHERIT
