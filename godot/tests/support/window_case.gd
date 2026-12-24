class_name WindowCase
extends StoryCase
## Base delle prove sulle finestre del diario: una pila, il tema vero, una partita d'esempio e le mani di chi gioca.

var hand: RealHand
var root: Control
var stack: WindowStack


func before_each() -> void:
	super()
	var layer := CanvasLayer.new()
	add_child(layer)
	root = Control.new()
	root.theme = WorkshopTheme.make()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	add_child(InputDevice.new())
	stack = WindowStack.new()
	root.add_child(stack)
	hand = RealHand.new()
	add_child(hand)


func after_each() -> void:
	InputDevice.current = InputDevice.Kind.KEYBOARD
	super()


func show_window(window: GameWindow) -> void:
	stack.open(window)
	await wait_frames(2)
	# Il foglio finisce di scivolare: chi clicca aspetta di vederlo fermo.
	await get_tree().create_timer(0.35).timeout


func focus() -> Control:
	return get_viewport().gui_get_focus_owner()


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
