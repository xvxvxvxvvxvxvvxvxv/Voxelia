class_name WindowCase
extends StoryCase
## Base delle prove sulle finestre di gioco: una pila col tema vero e le mani di chi gioca. Le stesse prove valgono da tastiera e da controller.

var hand: RealHand
var stack := WindowStack.new()
var root := Control.new()
## Vero: tutto quello che si preme passa dal controller.
var is_pad: bool = false


func before_each() -> void:
	await super()
	hand = RealHand.new()
	add_child(hand)
	add_child(InputDevice.new())
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = ThemeScaler.scaled(WorkshopTheme.make(), 1.0)
	add_child(root)
	root.add_child(stack)


func after_each() -> void:
	InputDevice.current = InputDevice.Kind.KEYBOARD
	await super()


func focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func confirm() -> void:
	await _press(KEY_ENTER, JOY_BUTTON_A)


func back() -> void:
	await _press(KEY_ESCAPE, JOY_BUTTON_B)


func down() -> void:
	await _press(KEY_DOWN, JOY_BUTTON_DPAD_DOWN)


func up() -> void:
	await _press(KEY_UP, JOY_BUTTON_DPAD_UP)


func right() -> void:
	await _press(KEY_RIGHT, JOY_BUTTON_DPAD_RIGHT)


func left() -> void:
	await _press(KEY_LEFT, JOY_BUTTON_DPAD_LEFT)


func _press(key: Key, button: JoyButton) -> void:
	if is_pad:
		await hand.pad(button)
	else:
		await hand.key(key)


## Preme [param move] finché il focus arriva dove dice [param is_there]. Falso se non ci arriva: è un comando irraggiungibile.
func walk(move: Callable, is_there: Callable, most: int = 30) -> bool:
	for i: int in most:
		if focus() != null and is_there.call(focus()):
			return true
		await move.call()
	return focus() != null and is_there.call(focus())


## Chi non si vede per intero, fra i nodi dati, rispetto a [param frame].
static func cut_off(nodes: Array, frame: Rect2) -> Array[String]:
	var cut: Array[String] = []
	for node: Control in nodes:
		if node.is_visible_in_tree() and not frame.grow(1.5).encloses(node.get_global_rect()):
			cut.append("%s %s fuori da %s" % [node, node.get_global_rect(), frame])
	return cut


## Che cosa non sta al suo posto in una finestra col banco: titolo, linguette, scheda, comandi, targhetta.
static func crowded(stall: StallWindow) -> Array[String]:
	var bad: Array[String] = cut_off([stall.card, stall.close_button, stall.tabs, stall._head] + stall.foot.get_children(), stall.desk.get_global_rect())
	bad.append_array(cut_off(stall.card._words.get_children() + stall.card.actions.get_children() + [stall.card._facts], stall.card.get_global_rect()))
	bad.append_array(cut_off([stall._plate], Rect2(0.0, 0.0, stall._panel.global_position.x, 4000.0)))
	var below: float = (stall.tabs if stall.tabs.visible else stall.counter.trays[0].wells[0] as Control).global_position.y
	if stall._title.global_position.y + stall._title.size.y * 0.9 > below:
		bad.append("il titolo copre quello che ha sotto")
	if stall._title.get_theme_font(&"font").get_string_size(stall._title.atr(stall._title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, stall._title.get_theme_font_size(&"font_size")).x > stall._title.size.x + 1.0:
		bad.append("il titolo è tagliato: " + stall._title.text)
	var low: GoodsWell = stall.counter.trays[-1].wells[-1]
	if stall.card.get_global_rect().position.y < low.global_position.y + low.hollow.y:
		bad.append("la scheda copre la merce")
	return bad


func show_window(window: GameWindow) -> void:
	stack.open(window)
	await wait_frames(2)
	# Il foglio finisce di scivolare: chi clicca aspetta di vederlo fermo.
	await get_tree().create_timer(0.35).timeout


func enlarge(scale: float) -> void:
	root.theme = ThemeScaler.scaled(WorkshopTheme.make(), scale)


## Tutto quello che si legge adesso.
func read(from: Node) -> String:
	var texts: PackedStringArray = []
	for node: Node in from.find_children("*", "Control", true, false):
		if node is Label and (node as Label).is_visible_in_tree():
			texts.append((node as Label).text)
		elif node is Button and (node as Button).is_visible_in_tree():
			texts.append((node as Button).text)
	return "\n".join(texts)


## Le scritte e i bottoni che escono dal foglio [param paper] o dallo schermo, se non stanno in qualcosa che scorre.
func spills(from: Control) -> Array:
	var problems: Array = []
	var screen := Rect2(Vector2.ZERO, root.size).grow(1.0)
	for node: Node in from.find_children("*", "Control", true, false):
		var piece := node as Control
		if not piece.is_visible_in_tree() or not (piece is Label or piece is Button) or _scrolls(piece, from):
			continue
		if not screen.encloses(piece.get_global_rect()):
			problems.append("fuori dallo schermo %s: %s" % [piece.get_global_rect(), piece.get("text")])
	return problems


static func _scrolls(piece: Node, top: Node) -> bool:
	var up: Node = piece.get_parent()
	while up != null and up != top:
		if up is ScrollContainer:
			return true
		up = up.get_parent()
	return false
