class_name ControlsPage
extends MenuPage
## I comandi che servono per giocare, con i tasti del dispositivo che si sta usando in quel momento.

const KEYS := InputDevice.Kind.KEYBOARD
const PAD := InputDevice.Kind.GAMEPAD
## Titolo del gruppo e righe: testo, azioni con la tastiera, azioni con il controller (una levetta conta una volta sola).
const GROUPS: Array[Array] = [
	["Movimento", [["Muoviti", "move_up/move_left/move_down/move_right", "move_up"], ["Schivata", "dodge", "dodge"], ["controls.camera", "camera_drag", "camera_up"], ["controls.zoom", "zoom_in", ""], ["controls.view", "toggle_view", ""]]],
	["Combattimento", [["Attacco", "attack", "attack"], ["controls.charged", "attack", "attack"], ["Affondo", "lunge", "lunge"], ["Pozione", "potion", "potion"], ["Abilità", "skill_1/skill_2/skill_3/skill_4", "skill_1/skill_2/skill_3/skill_4"], ["controls.lock", "lock_target", "lock_target"]]],
	["Gioco", [["Interagisci", "interact", "interact"], ["Zaino", "inventory", "inventory"], ["Missioni", "quests", "quests"], ["Diario", "diary", ""], ["Mappa", "map", "map"], ["Pausa", "pause", "pause"]]],
]



## Una riga dell'elenco. Se il dispositivo in uso non ha un tasto per quell'azione, la riga non c'è.
class Line extends HBoxContainer:
	var devices: Array[int] = []

	func _ready() -> void:
		add_to_group(InputGlyph.GROUP)
		refresh()

	func refresh() -> void:
		visible = InputDevice.current in devices


func _init() -> void:
	super("Comandi")
	explain("controls.help")
	for group: Array in GROUPS:
		if group != GROUPS[0]:
			var gap := Control.new()
			gap.custom_minimum_size.y = 8.0
			body.add_child(gap)
		body.add_child(ArtInterface.label(group[0] as String, &"Heading"))
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override(&"h_separation", 56)
		grid.add_theme_constant_override(&"v_separation", 8)
		body.add_child(grid)
		for entry: Array in group[1]:
			grid.add_child(_line(entry))


func _line(entry: Array) -> Control:
	var line := Line.new()
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_theme_constant_override(&"separation", 5)
	var text: Label = ArtInterface.label(entry[0] as String, &"Ink")
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(text)
	for device: Array in [[KEYS, entry[1]], [PAD, entry[2]]]:
		for action: String in (device[1] as String).split("/", false):
			if device[0] not in line.devices:
				line.devices.append(device[0] as int)
			var glyph := InputGlyph.new(action, 36.0)
			glyph.only_on = device[0]
			glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			line.add_child(glyph)
	return line
