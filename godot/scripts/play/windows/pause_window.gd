class_name PauseWindow
extends MenuPage
## La pausa: il foglio dei comandi e, accanto, l'eroe sul suo piatto con il punto a cui si è arrivati. Non sa aprire le altre finestre né
## salvare: lo chiede.

## Si vuole un'altra finestra: «quests», «diary», «map», «settings», «controls». Tutte tranne la mappa le fa [method sheet_for].
signal asked(window: StringName)
## «Salva ed esci».
signal quit_wanted

const ENTRIES: Array[Array] = [
	[&"resume", "Continua", &"play"], [&"quests", "Missioni", &"scroll"], [&"diary", "Diario", &"book"], [&"map", "Mappa", &"map"],
	[&"settings", "Impostazioni", &"gear"], [&"controls", "Comandi", &"keys"], [&"quit", "pause.save_quit", &"exit"],
]
const CARD_WIDE: float = 384.0
const STAND_TALL: float = 532.0

var journey: Journey
var buttons: Dictionary[StringName, Button] = {}
var stand: HeroStand


func _init(of_journey: Journey) -> void:
	super("Pausa")
	journey = of_journey
	back.visible = false
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 32)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# Il contorno della matita esce dai bottoni: senza margine il foglio lo taglierebbe.
	var frame := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		frame.add_theme_constant_override(side, 8)
	frame.add_child(row)
	body.add_child(frame)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override(&"separation", 14)
	row.add_child(list)
	for entry: Array in ENTRIES:
		list.add_child(_button(entry[0] as StringName, entry[1] as String, entry[2] as StringName))
	row.add_child(_card())


func _button(id: StringName, text: String, icon: StringName) -> Button:
	var button := Button.new()
	button.text = text
	button.icon = Pictogram.texture(icon, WorkshopTheme.INK, Color("9a6d40"))
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.add_theme_constant_override(&"icon_max_width", 40)
	button.add_theme_constant_override(&"h_separation", 18)
	button.expand_icon = true
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 86.0
	button.pressed.connect(_choose.bind(id))
	button.focus_entered.connect(func() -> void: explain("pause.%s.help" % id))
	button.mouse_entered.connect(func() -> void: explain("pause.%s.help" % id))
	if InputMap.has_action(id):
		var glyph := InputGlyph.new(id, 32.0)
		# Il diario non ha un pulsante suo sul controller: lì si apre da qui.
		glyph.only_on = -1 if InputGlyph._event_of(id, InputDevice.Kind.GAMEPAD) != null else int(InputDevice.Kind.KEYBOARD)
		glyph.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		button.resized.connect(func() -> void: glyph.center_on(Vector2(button.size.x - 36.0, button.size.y * 0.5 - 3.0)))
		button.add_child(glyph)
	buttons[id] = button
	return button


func _choose(id: StringName) -> void:
	match id:
		&"resume":
			leave()
		&"quit":
			quit_wanted.emit()
		_:
			asked.emit(id)


## La finestra di una voce della pausa. La mappa non c'è: la fa chi sa in che zona si è.
static func sheet_for(which: StringName, of_journey: Journey) -> GameWindow:
	match which:
		&"quests":
			return QuestWindow.new(of_journey)
		&"diary":
			return DiaryWindow.new(of_journey)
		&"settings":
			return SettingsPage.new()
		&"controls":
			return ControlsPage.new()
	push_error("la pausa non ha una finestra «%s»" % which)
	return null


# ---------------------------------------------------------------- l'eroe
func _card() -> Control:
	var card := VBoxContainer.new()
	card.custom_minimum_size.x = CARD_WIDE
	card.add_theme_constant_override(&"separation", 4)
	var board: WoodPlank = WoodPlank.walnut()
	board.custom_minimum_size = Vector2(CARD_WIDE, STAND_TALL)
	card.add_child(board)
	stand = HeroStand.new(journey, Vector2i(int(CARD_WIDE), int(STAND_TALL)))
	board.add_child(stand)
	var gap := Control.new()
	gap.custom_minimum_size.y = 6.0
	card.add_child(gap)
	var name_label: Label = _line(journey.hero_name, &"Heading")
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	card.add_child(name_label)
	var hero: HeroSheet = journey.hero
	var level := HBoxContainer.new()
	level.add_theme_constant_override(&"separation", 14)
	level.add_child(_line(tr("Livello {0}").format([hero.level]), &"InkStrong"))
	level.add_child(CubeTally.new(floori(hero.xp * 8.0 / hero.xp_needed()), 8, WorkshopCraft.MUSTARD, 22.0))
	card.add_child(level)
	card.add_child(_line("%s · %s" % [tr("Giorno {0}").format([journey.clock.day()]), journey.clock.text()], &"Ink"))
	card.add_child(_line(tr("pause.playtime").format([time_played(journey.playtime)]), &"Small"))
	return card


static func _line(text: String, variant: StringName) -> Label:
	var node: Label = ArtInterface.label(text, variant)
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return node


## «3 h 25 min», «25 min».
static func time_played(seconds: float) -> String:
	var minutes: int = floori(seconds / 60.0)
	return "%d min" % minutes if minutes < 60 else "%d h %02d min" % [minutes / 60, minutes % 60]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		leave()
		return
	for id: StringName in [&"quests", &"diary", &"map"]:
		if event.is_action_pressed(id):
			get_viewport().set_input_as_handled()
			asked.emit(id)
			return
	super(event)
