class_name SwatchRow
extends OptionRow
## Una scelta di colore: ritagli di stoffa o tasselli di legno, tutti in vista. Quello scelto è più grande, sollevato e cerchiato a matita:
## si riconosce anche senza distinguere i colori.

const SIDE: float = 44.0
const GROWN: float = 1.18

var swatches: Array[Control] = []
var chosen: int = 0


## [param colors] sono scritti come nelle tabelle («#ffdfc0»); null è «niente».
func _init(text: String, explanation: String, colors: Array, current: int, is_cloth: bool) -> void:
	super(text, explanation)
	for gap: StringName in [&"h_separation", &"v_separation"]:
		side.add_theme_constant_override(gap, 10)
	for i: int in colors.size():
		var paint := ShaderMaterial.new()
		paint.shader = load("res://shaders/ui/swatch.gdshader")
		paint.set_shader_parameter(&"box", Vector2(SIDE, SIDE))
		paint.set_shader_parameter(&"cloth", is_cloth)
		paint.set_shader_parameter(&"nothing", colors[i] == null)
		paint.set_shader_parameter(&"seed", i * 0.137)
		var piece := ColorRect.new()
		piece.color = Color(colors[i] as String) if colors[i] != null else Color.WHITE
		piece.material = paint
		piece.custom_minimum_size = Vector2(SIDE, SIDE)
		piece.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		piece.pivot_offset = Vector2(SIDE, SIDE) * 0.5
		piece.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		piece.mouse_entered.connect(looked_at.emit)
		piece.gui_input.connect(_on_piece_input.bind(i))
		swatches.append(piece)
		side.add_child(piece)
	chosen = clampi(current, 0, colors.size() - 1)
	side.draw.connect(_draw_mark)
	side.sort_children.connect(side.queue_redraw)
	_refresh()


func choose(index: int) -> void:
	if index == chosen:
		return
	chosen = index
	_refresh()
	picked.emit(chosen)


func step(direction: int) -> void:
	choose(clampi(chosen + direction, 0, swatches.size() - 1))


func confirm() -> void:
	choose((chosen + 1) % swatches.size())


func _on_piece_input(event: InputEvent, index: int) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		choose(index)
		grab_focus()
		accept_event()


func _refresh() -> void:
	for i: int in swatches.size():
		swatches[i].scale = Vector2.ONE * (GROWN if i == chosen else 1.0)
	side.queue_redraw()


## Il cerchio a matita e l'ombra del pezzo sollevato: stanno dietro al campione.
func _draw_mark() -> void:
	var piece: Control = swatches[chosen]
	var box := Rect2(piece.position, Vector2(SIDE, SIDE)).grow(SIDE * (GROWN - 1.0) * 0.5 + 5.0)
	var ring := StyleBoxFlat.new()
	ring.bg_color = Color(WorkshopCraft.CHALK, 0.85)
	ring.border_color = WorkshopTheme.INK
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(11)
	side.draw_style_box(ring, box)
