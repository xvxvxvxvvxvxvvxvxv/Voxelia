class_name MapWindow
extends GameWindow
## La mappa grande: una tavola di legno intagliata appoggiata davanti al mondo, e accanto un foglio con il nome del posto, la legenda e i
## comandi. Come nell'originale si vede subito tutto: non c'è nebbia da esplorare.

const SHEET: float = 404.0
const EDGE: float = 52.0
const FRAME: float = 26.0
const GAP: float = 30.0

var board: MapBoard
var _title: String
var _frame := WoodPlank.new(WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK, 0.0, 2.0)
var _legend := GridContainer.new()


## [param title] è il nome della zona, da tradurre. Da dentro una casa si passa la mappa di fuori ([method ZoneMap.outdoors_of]), con
## [param hero_at] sull'edificio.
func _init(map: ZoneMap, hero_at: Vector2, facing: Vector2, title: String) -> void:
	super()
	_title = title
	board = MapBoard.new(map, hero_at, facing)
	var dusk := ColorRect.new()
	dusk.color = Color(0.09, 0.05, 0.03, 0.62)
	dusk.set_anchors_preset(Control.PRESET_FULL_RECT)
	dusk.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dusk)
	_frame.shape(16.0, 8.0)
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame.offset_left = EDGE
	_frame.offset_top = EDGE
	_frame.offset_right = -EDGE - SHEET - GAP
	_frame.offset_bottom = -EDGE
	add_child(_frame)
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.offset_left = FRAME
	board.offset_top = FRAME
	board.offset_right = -FRAME
	board.offset_bottom = -FRAME
	_frame.add_child(board)
	_build_sheet()


func _ready() -> void:
	board.grab_focus()
	board.show_all()
	_fill_legend()
	_frame.modulate.a = 0.0
	var show: Tween = create_tween().set_parallel()
	show.tween_property(_frame, ^"modulate:a", 1.0, 0.16)
	show.tween_property(_frame, ^"position:y", EDGE, 0.26).from(EDGE + 46.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _build_sheet() -> void:
	var sheet := KraftSheet.new()
	sheet.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	sheet.offset_left = -EDGE - SHEET
	sheet.offset_right = -EDGE
	sheet.offset_top = EDGE + 10.0
	sheet.offset_bottom = -EDGE - 10.0
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(sheet)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 10)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 30.0
	column.offset_right = -26.0
	column.offset_top = 26.0
	column.offset_bottom = -26.0
	sheet.add_child(column)
	column.add_child(ArtInterface.label("Mappa", &"Small"))
	var name_label: Label = ArtInterface.label(_title, &"Heading")
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(name_label)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	_legend.columns = 2
	_legend.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_legend.add_theme_constant_override(&"h_separation", 14)
	_legend.add_theme_constant_override(&"v_separation", 5)
	scroll.add_child(_legend)
	column.add_child(_keys("map.move", ["move_up", "move_left", "move_down", "move_right"], ["move_up"]))
	column.add_child(_keys("map.zoom", ["zoom_in"], ["camera_up"]))
	column.add_child(_command("map.next", &"tab_next", func() -> void: board.next_stop(1)))
	column.add_child(_command("map.where", &"ui_accept", board.show_hero))
	column.add_child(_command("map.whole", &"", board.show_all))
	column.add_child(_command("Chiudi", &"ui_cancel", leave))


## Un comando si può cliccare, e accanto c'è il tasto che fa la stessa cosa: il focus resta sulla tavola.
func _command(text: String, action: StringName, run: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var button := Button.new()
	button.text = text
	button.theme_type_variation = &"Quiet"
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(run)
	row.add_child(button)
	var seat := CenterContainer.new()
	seat.custom_minimum_size.x = 74.0
	seat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if action != &"":
		seat.add_child(InputGlyph.new(action, 36.0))
	row.add_child(seat)
	return row


func _keys(text: String, with_keys: Array[String], with_pad: Array[String]) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_label: Label = ArtInterface.label(text, &"Ink")
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	for device: Array in [[InputDevice.Kind.KEYBOARD, with_keys], [InputDevice.Kind.GAMEPAD, with_pad]]:
		for action: String in device[1]:
			var glyph := InputGlyph.new(action, 34.0)
			glyph.only_on = device[0]
			glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(glyph)
	return row


## Solo i segni che su questa mappa ci sono davvero.
func _fill_legend() -> void:
	var present: Array[StringName] = [&"hero"]
	for mark: ZoneMap.Mark in board.map.marks:
		var pin: StringName = MapPins.name_of(mark)
		if pin not in present:
			present.append(pin)
	for pin: StringName in [&"hero"] + MapPins.NAMES.slice(0, -1):
		if pin not in present:
			continue
		var icon := TextureRect.new()
		icon.texture = MapPins.picture(pin)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(34.0, 34.0)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_legend.add_child(icon)
		var text: Label = ArtInterface.label(MapPins.TITLES[pin], &"Ink")
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_legend.add_child(text)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"map"):
		get_viewport().set_input_as_handled()
		leave()
	else:
		super(event)
