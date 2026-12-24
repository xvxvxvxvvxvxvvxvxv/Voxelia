class_name CubeRow
extends OptionRow
## Una quantità in cubetti, come la vita dell'eroe: si contano a colpo d'occhio, senza doverne distinguere il colore.

const CUBE := Vector2(30.0, 36.0)
## Da un cubetto al successivo.
const STEP: float = 36.0

var track := Control.new()
var filled: int = 0
var _low: float
var _unit: float
var _count: int
var _paint: Color
var _number := Label.new()


func _init(text: String, explanation: String, low: float, high: float, unit: float, current: float, paint: Color) -> void:
	super(text, explanation)
	_low = low
	_unit = unit
	_count = roundi((high - low) / unit)
	_paint = paint
	filled = clampi(roundi((current - low) / unit), 0, _count)
	for gap: StringName in [&"h_separation", &"v_separation"]:
		side.add_theme_constant_override(gap, 16)
	track.custom_minimum_size = Vector2(STEP * _count, CUBE.y)
	track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	track.draw.connect(_draw_cubes)
	track.gui_input.connect(_on_track_input)
	track.mouse_entered.connect(looked_at.emit)
	side.add_child(track)
	_number.theme_type_variation = &"InkStrong"
	_number.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	side.add_child(_number)
	theme_changed.connect(_refresh)
	_refresh()


func value() -> float:
	return _low + filled * _unit


func fill(count: int) -> void:
	var valid: int = clampi(count, 0, _count)
	if valid != filled:
		filled = valid
		_refresh()
		picked.emit(value())


func step(direction: int) -> void:
	fill(filled + direction)


func confirm() -> void:
	fill(0 if filled == _count else filled + 1)


func _on_track_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	var motion := event as InputEventMouseMotion
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		var under: int = floori(button.position.x / STEP) + 1
		# Il primo cubetto, se è l'unico rimasto, si toglie: altrimenti con il mouse non si arriverebbe mai a zero.
		fill(0 if under == 1 and filled == 1 else under)
		grab_focus(true)
		track.accept_event()
	elif motion != null and motion.button_mask & MOUSE_BUTTON_MASK_LEFT:
		fill(ceili(motion.position.x / STEP))
		track.accept_event()


func _refresh() -> void:
	_number.text = "%d%%" % roundi(value() * 100.0)
	# Lo spazio del numero più lungo: i cubetti non si spostano mentre si regola.
	_number.custom_minimum_size.x = _number.get_theme_font(&"font").get_string_size("100%", HORIZONTAL_ALIGNMENT_LEFT, -1, _number.get_theme_font_size(&"font_size")).x + 4.0
	track.queue_redraw()


func _draw_cubes() -> void:
	for i: int in _count:
		var box := Rect2(Vector2(i * STEP + 3.0, 0.0), CUBE)
		if i < filled:
			track.draw_rect(box, _paint.darkened(0.42))
			track.draw_rect(Rect2(box.position, Vector2(box.size.x, box.size.y - 7.0)), _paint)
			track.draw_rect(Rect2(box.position, Vector2(box.size.x, 6.0)), _paint.lightened(0.28))
		else:
			track.draw_rect(Rect2(box.position + Vector2(0.0, 4.0), box.size - Vector2(0.0, 4.0)), Color(WorkshopTheme.INK, 0.2))
			track.draw_rect(Rect2(box.position + Vector2(0.0, 4.0), Vector2(box.size.x, 4.0)), Color(WorkshopTheme.INK, 0.25))
