@abstract
class_name GameWindow
extends Control
## Una finestra sopra il gioco: dialogo, bottega, missioni, mappa, pausa. Sta in un [WindowStack], che ferma il mondo finché ce n'è una.
## Chi la scrive mette il contenuto in [code]_ready[/code], dà il focus al primo comando e, se serve, salva in [method _on_leave].

signal closed

var _is_leaving: bool = false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Chiude la finestra, una volta sola.
func leave() -> void:
	if _is_leaving:
		return
	_is_leaving = true
	_on_leave()
	closed.emit()


## Che cosa fare prima di togliersi: salvare, di solito.
func _on_leave() -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		leave()
