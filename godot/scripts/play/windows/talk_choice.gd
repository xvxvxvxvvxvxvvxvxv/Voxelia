class_name TalkChoice
extends PlankButton
## Una cosa che si può dire o fare parlando con qualcuno: segno, frase, riga piccola, prezzo e il numero da premere sulla tastiera.

## Il segno di ogni tipo di opzione; quello che manca è una domanda.
const ICONS: Dictionary[StringName, StringName] = {
	&"listen": &"story", &"next": &"story", &"tale": &"story", &"journal": &"story", &"oath": &"crown", &"quest_accept": &"quest", &"quest_deliver": &"check",
	&"shop": &"coin", &"smith": &"coin", &"upgrade": &"hammer", &"alchemist": &"potion", &"heal": &"heart", &"inn": &"bed", &"motel": &"bed", &"song": &"music", &"sell": &"coin",
	&"learn": &"attack", &"drink": &"potion", &"goodbye": &"leave",
}
## Le cose che portano avanti la storia o una missione: di solito se ne vuole una di queste.
const MAIN: Array[StringName] = [&"listen", &"next", &"oath", &"quest_accept", &"quest_deliver"]
const QUIET: Array[StringName] = [&"question", &"goodbye"]

var option: TalkOption


func _init(what: TalkOption, place: int, gold: int) -> void:
	option = what
	var is_main: bool = what.kind in MAIN
	super(&"PlankMain" if is_main else (&"PlankQuiet" if what.kind in QUIET else &"Plank"))
	disabled = not what.is_enabled
	focus_mode = Control.FOCUS_ALL if what.is_enabled else Control.FOCUS_NONE
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override(&"separation", 0)
	inside.add_child(stack)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 14)
	stack.add_child(line)
	var ink: Color = WorkshopCraft.CHALK if is_main else WorkshopTheme.INK
	var glow: Color = Color("e39a86") if is_main else Color("a37440")
	line.add_child(InkSign.new(ICONS.get(what.kind, &"question") as StringName, 32.0, ink, glow))
	var words: Label = _text(what.label, &"PlankTextLight" if is_main else &"PlankText")
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(words)
	if what.note != null:
		# La spiegazione corre sotto, larga quanto l'asse: accanto al prezzo andrebbe a capo di continuo.
		var under := MarginContainer.new()
		under.mouse_filter = Control.MOUSE_FILTER_IGNORE
		under.add_theme_constant_override(&"margin_left", 46)
		under.add_child(_text(what.note, &"PlankNoteLight" if is_main else &"PlankNote"))
		stack.add_child(under)
	if what.cost > 0 and what.is_enabled:
		line.add_child(PriceMark.new(what.cost, gold >= what.cost))
	if place < 9:
		line.add_child(NumberKey.new(place + 1))
	if disabled:
		inside.modulate.a = 0.85


func _text(phrase: Phrase, variant: StringName) -> Label:
	var node: Label = ArtInterface.label(phrase.text(), variant)
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node


## Il numero da premere: si vede solo mentre si usa la tastiera.
class NumberKey extends Control:
	const SIDE: float = 30.0
	var number: int

	func _init(which: int) -> void:
		number = which
		custom_minimum_size = Vector2(SIDE, SIDE)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_to_group(InputGlyph.GROUP)
		refresh()

	func refresh() -> void:
		visible = InputDevice.current == InputDevice.Kind.KEYBOARD

	func _draw() -> void:
		var box := Rect2(Vector2.ZERO, Vector2(SIDE, SIDE))
		var cap := StyleBoxFlat.new()
		cap.bg_color = get_theme_color(&"edge", &"InputGlyph")
		cap.set_corner_radius_all(7)
		draw_style_box(cap, box)
		cap.bg_color = get_theme_color(&"cap", &"InputGlyph")
		cap.set_corner_radius_all(5)
		draw_style_box(cap, Rect2(2.0, 2.0, SIDE - 4.0, SIDE - 7.0))
		var font: Font = get_theme_font(&"font", &"InputGlyph")
		draw_string(font, Vector2(0.0, 21.0), str(number), HORIZONTAL_ALIGNMENT_CENTER, SIDE, 19, get_theme_color(&"letter", &"InputGlyph"))
