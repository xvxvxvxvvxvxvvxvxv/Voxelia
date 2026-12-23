class_name TapestryInterface
extends ArtInterface
## L'Arazzo: lana e lino. L'HUD è un fregio lungo il bordo in basso; lo zaino è il telo che si tesse sopra di lui,
## con l'eroe sul prato, gli oggetti ricamati ai lati e gli scudi appesi agli alberi.

const BELOW: float = 126.0 ## quanto manca dal telo al fondo della finestra, in pixel: il fregio, meno l'orlo che ci finisce sotto
const FRINGE: float = 20.0 ## quante file d'ordito si vedono sopra la trama mentre si tesse
const LEFT: float = 17.0
const RIGHT: float = 465.0
const PITCH: float = 40.0
const CELLS_TOP: float = 47.0
const PANELS := Rect2(0.0, 173.0, 158.0, 130.0)
const LIGHT_INK := Color("6b5238")
const GOOD := Color("3f6340")
const BAD := Color("a5352b")

var _studio: ItemStudio
var _frieze: TapestryFrieze
var _banner := Control.new()
var _bag := Control.new()
var _inner := Control.new()
var _desk := Control.new() ## il disegno di progetto, al centro del telo
var _cloth := TapestryGround.SIZE ## quanti punti è grande il telo
var _risen: float = 0.0
var _loom: Loom
var _ground: ImageTexture
var _patches: Array[WovenPatch] = []
var _cells: Array[WovenPatch] = []
var _tabs: Dictionary[StringName, WovenPatch] = {}
var _worn: Dictionary[StringName, WovenPatch] = {}
var _mottos: Dictionary[StringName, Label] = {}
var _figure: SubViewport
var _count: Label
var _order: WovenPatch
var _numbers := GridContainer.new()
var _sheet := VBoxContainer.new()


func look() -> Theme:
	var theme := Theme.new()
	var pixel: Font = load("res://resources/fonts/jersey_25.res")
	var plain: Font = load("res://resources/fonts/jersey_20.res")
	var gothic: Font = load("res://resources/fonts/jacquard_24.res")
	theme.default_font = plain
	theme.default_font_size = 30
	theme.set_color(&"font_color", &"Label", Stitch.INK)
	for variant: Array in [[&"Title", gothic, 92, Stitch.INK], [&"Heading", gothic, 50, Stitch.INK], [&"Level", gothic, 66, Stitch.LINEN],
			[&"Wind", pixel, 44, Stitch.MADDER], [&"Small", plain, 26, LIGHT_INK], [&"Strong", pixel, 34, Stitch.INK], [&"Yarn", pixel, 32, Stitch.LINEN]]:
		var type: StringName = variant[0]
		theme.set_type_variation(type, &"Label")
		theme.set_font(&"font", type, variant[1] as Font)
		theme.set_font_size(&"font_size", type, variant[2] as int)
		theme.set_color(&"font_color", type, variant[3] as Color)
	theme.set_color(&"font_outline_color", &"Yarn", Stitch.INK)
	theme.set_constant(&"outline_size", &"Yarn", 8)
	theme.set_font(&"font", &"Button", pixel)
	theme.set_font_size(&"font_size", &"Button", 32)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		theme.set_color(state, &"Button", Stitch.LINEN)
	theme.set_font(&"font", &"InputGlyph", pixel)
	theme.set_color(&"cap", &"InputGlyph", Stitch.LINEN)
	theme.set_color(&"edge", &"InputGlyph", Stitch.INK)
	theme.set_color(&"letter", &"InputGlyph", Stitch.INK)
	return theme


## Luce piatta: negli arazzi il volume lo fanno le tinte, non le ombre.
func _studio_light(frame: SubViewport) -> void:
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42.0, -38.0, 0.0)
	frame.add_child(key)
	var air := Environment.new()
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_energy = 0.0
	air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var world := WorldEnvironment.new()
	world.environment = air
	frame.add_child(world)


# ---------------------------------------------------------------- HUD
func _build_hud() -> void:
	_studio = ItemStudio.new(34, _studio_light)
	add_child(_studio)
	_build_banner()
	_frieze = TapestryFrieze.new(hero, stage)
	root.add_child(_frieze)


## La cosa da fare: uno stendardo a due code appeso al bordo in alto.
func _build_banner() -> void:
	var goal: PackedStringArray = objective()
	var loom := Loom.new(Rect2(12.0, 0.0, 196.0, 58.0))
	loom.weaving.connect(_weave_banner)
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_banner)
	_banner.add_child(loom)
	var chapter: Label = label(goal[0], &"Small")
	chapter.position = Vector2(138.0, 24.0)
	_banner.add_child(chapter)
	var body: Label = label(goal[1])
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_constant_override(&"line_spacing", -6)
	place(body, Rect2(138.0, 50.0, 470.0, 70.0))
	_banner.add_child(body)


func _weave_banner(canvas: CanvasItem) -> void:
	for x: float in [14.0, 178.0]:
		canvas.draw_rect(Rect2(x, 0.0, 4.0, 5.0), Stitch.INK)
		canvas.draw_rect(Rect2(x + 1.0, 0.0, 2.0, 5.0), Stitch.GOLD)
	for layer: Array in [[0.0, Stitch.INK], [1.0, Stitch.RED], [3.0, Stitch.LINEN]]:
		var inset: float = layer[0]
		for row: int in range(int(inset), 54 - int(inset)):
			# Le due code: in fondo la stoffa si apre a coda di rondine.
			var cut: float = maxf(0.0, (row + inset * 2.0 - 43.0) * 4.0)
			var from: float = inset
			var wide: float = 196.0 - inset * 2.0
			var y: float = 4.0 + row
			if cut <= 0.0:
				canvas.draw_rect(Rect2(from, y, wide, 1.0), layer[1] as Color)
			else:
				var half: float = maxf(0.0, wide * 0.5 - cut)
				canvas.draw_rect(Rect2(from, y, half, 1.0), layer[1] as Color)
				canvas.draw_rect(Rect2(from + wide - half, y, half, 1.0), layer[1] as Color)
	Stitch.shield(canvas, Rect2(7.0, 11.0, 24.0, 28.0), Stitch.BLUE, Stitch.GOLD)
	canvas.draw_texture_rect(Stitch.sign(&"crown", Stitch.GOLD, Color("f6df9a")), Rect2(11.0, 14.0, 16.0, 16.0), false)


func _refresh_hud() -> void:
	_frieze.refresh()


# ---------------------------------------------------------------- zaino
func _build_bag() -> void:
	_bag.clip_contents = true
	_bag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_bag)
	root.move_child(_bag, 1)
	_bag.add_child(_inner)
	_loom = Loom.new(Rect2(Vector2.ZERO, TapestryGround.SIZE), 0.05)
	_loom.mouse_filter = Control.MOUSE_FILTER_STOP
	_loom.weaving.connect(_weave_bag)
	_inner.add_child(_loom)
	_inner.add_child(pin(_desk, Vector2.ZERO))
	_ground = TapestryGround.weave(_quiet())
	_build_figure()
	var title: Label = label("Zaino", &"Title")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sew(title, Rect2(252.0, 13.0, 136.0, 30.0))
	_count = label("", &"Yarn")
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sew(_count, Rect2(252.0, 48.0, 136.0, 12.0))
	for i: int in FILTERS.size():
		var tab: WovenPatch = _patch(WovenPatch.Shape.TAB, Rect2(LEFT + i * 32.0, 16.0, 30.0, 24.0), Stitch.BLUE, set_filter.bind(FILTERS[i][0] as StringName))
		tab.tooltip_text = tr(FILTERS[i][1] as String)
		_tabs[FILTERS[i][0] as StringName] = tab
	_order = _patch(WovenPatch.Shape.BUTTON, Rect2(RIGHT, 16.0, 104.0, 24.0), Stitch.BLUE, next_order)
	var close: WovenPatch = _patch(WovenPatch.Shape.BUTTON, Rect2(RIGHT + 108.0, 16.0, 50.0, 24.0), Stitch.NIGHT, toggle_bag)
	close.text = "Chiudi"
	var key := InputGlyph.new(&"ui_cancel", 32.0)
	close.add_child(key)
	key.center_on(Vector2(0.0, 2.0))
	for i: int in 24:
		var column: int = i % 8
		var x: float = LEFT + column * PITCH if column < 4 else RIGHT + (column - 4) * PITCH
		var cell: WovenPatch = _patch(WovenPatch.Shape.CELL, Rect2(x, CELLS_TOP + floori(i / 8.0) * PITCH, 38.0, 38.0), Stitch.NIGHT)
		cell.pressed.connect(func() -> void:
			if cell.item != null:
				choose(cell.item))
		_cells.append(cell)
	_build_worn()
	_numbers.columns = 3
	_numbers.add_theme_constant_override(&"h_separation", 16)
	_numbers.add_theme_constant_override(&"v_separation", 12)
	_sew(_numbers, Rect2(LEFT + 12.0, PANELS.position.y + 10.0, 134.0, 84.0))
	var best: WovenPatch = _patch(WovenPatch.Shape.BUTTON, Rect2(LEFT + 8.0, 278.0, 142.0, 19.0), Stitch.GREEN.darkened(0.25), wear_best)
	best.text = "bag.wear_best"
	_sheet.add_theme_constant_override(&"separation", 0)
	_sew(_sheet, Rect2(RIGHT + 8.0, PANELS.position.y + 5.0, 142.0, 98.0))
	wear_button = _patch(WovenPatch.Shape.BUTTON, Rect2(RIGHT + 8.0, 278.0, 78.0, 19.0), Stitch.MADDER, wear_selected)
	lock_button = _patch(WovenPatch.Shape.BUTTON, Rect2(RIGHT + 90.0, 278.0, 60.0, 19.0), Stitch.BLUE, toggle_lock)
	root.resized.connect(_fit_cloth)
	_fit_cloth()


## Il telo copre la finestra fino al fregio: se è più grande del progetto se ne tesse uno più grande.
func _fit_cloth() -> void:
	var size := Vector2i((Vector2(root.size.x, root.size.y - BELOW) / Stitch.SIDE).ceil())
	if size != _cloth:
		_cloth = size
		_ground = TapestryGround.weave(_quiet(), _cloth)
		_loom.fit(Rect2(Vector2.ZERO, _cloth))
		_desk.position = Vector2(TapestryGround.shift(_cloth)) * Stitch.SIDE
	_rise(_risen)


## Dove il ricamo dei fiori disturberebbe.
func _quiet() -> Array[Rect2]:
	return [
		Rect2(0.0, 0.0, 178.0, 306.0), Rect2(462.0, 0.0, 178.0, 306.0), Rect2(246.0, 10.0, 148.0, 52.0),
		Rect2(262.0, 108.0, 116.0, 160.0), Rect2(176.0, 16.0, 80.0, 232.0), Rect2(384.0, 16.0, 80.0, 232.0),
		Rect2(242.0, 278.0, 22.0, 18.0), Rect2(374.0, 276.0, 22.0, 18.0),
	]


func _patch(kind: WovenPatch.Shape, box: Rect2, tone: Color, action: Callable = Callable()) -> WovenPatch:
	var patch := WovenPatch.new(kind, box, tone)
	patch.changed.connect(_loom.again)
	if action.is_valid():
		patch.pressed.connect(action)
	_desk.add_child(patch)
	_patches.append(patch)
	return patch


func _sew(node: Control, box: Rect2) -> void:
	place(node, Rect2(box.position * Stitch.SIDE, box.size * Stitch.SIDE))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_desk.add_child(node)


func _build_figure() -> void:
	_figure = SubViewport.new()
	_figure.size = Vector2i(176, 208)
	_figure.own_world_3d = true
	_figure.transparent_bg = true
	_studio_light(_figure)
	var model := VoxelFigure.new(VoxelModel.named("personaggi/eroe"), 7)
	model.rotation.y = 0.35
	_figure.add_child(model)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.4
	_figure.add_child(camera)
	camera.look_at_from_position(Vector3(0.0, 2.4, 8.0), Vector3(0.0, 1.02, 0.0))
	_inner.add_child(_figure)


## Quattro scudi appesi agli alberi, ognuno con il suo motto: il nome di quello che si indossa.
func _build_worn() -> void:
	for i: int in GearItem.SLOTS.size():
		var slot: StringName = [&"w", &"h", &"s", &"c"][i]
		var middle: float = 216.0 if i % 2 == 0 else 424.0
		var top: float = 76.0 if i < 2 else 170.0
		var shield: WovenPatch = _patch(WovenPatch.Shape.SHIELD, Rect2(middle - 24.0, top, 48.0, 56.0), Stitch.NIGHT)
		shield.pressed.connect(func() -> void:
			if hero.backpack.worn.get(slot) != null:
				choose(hero.backpack.worn[slot]))
		_worn[slot] = shield
		var motto: Label = label("", &"Small")
		motto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		motto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_sew(motto, Rect2(middle - 36.0, top + 58.0, 72.0, 13.0))
		_mottos[slot] = motto


func _show_bag(open: bool, at_once: bool) -> void:
	_figure.render_target_update_mode = SubViewport.UPDATE_ALWAYS if open else SubViewport.UPDATE_DISABLED
	_banner.visible = not open
	if at_once:
		_bag.visible = open
		_loom.rest(not open)
		_rise(1.0 if open else 0.0)
		return
	_bag.visible = true
	_loom.rest(false)
	var move: Tween = create_tween()
	move.tween_method(_rise, 0.0 if open else 1.0, 1.0 if open else 0.0, 0.45 if open else 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	if not open:
		move.tween_callback(func() -> void:
			_bag.hide()
			_loom.rest(true))


## Il telo si tesse dal fregio in su, una fila dopo l'altra; in cima si vede l'ordito.
func _rise(amount: float) -> void:
	_risen = amount
	var line: float = floorf((1.0 - amount) * _cloth.y)
	var top: float = maxf(0.0, line - FRINGE) * Stitch.SIDE
	var tall: float = root.size.y - BELOW
	place(_bag, Rect2(0.0, top, root.size.x, tall - top))
	_inner.position.y = tall - _cloth.y * Stitch.SIDE - top
	_loom.glass.set_shader_parameter(&"weave_line", line)


func _weave_bag(canvas: CanvasItem) -> void:
	canvas.draw_texture(_ground, Vector2.ZERO)
	canvas.draw_set_transform(Vector2(TapestryGround.shift(_cloth)))
	Stitch.outlined(canvas, _figure.get_texture(), Rect2(232.0, 66.0, 176.0, 208.0))
	Stitch.scroll(canvas, Rect2(252.0, 15.0, 136.0, 28.0))
	for x: float in [LEFT, RIGHT]:
		Stitch.patch(canvas, Rect2(Vector2(x, PANELS.position.y), PANELS.size), Stitch.LINEN, Stitch.CORD)
		canvas.draw_rect(Rect2(Vector2(x, PANELS.position.y), PANELS.size).grow(-4.0), Stitch.CORD, false, 1.0)
	for slot: StringName in _worn:
		var shield: Rect2 = _worn[slot].box
		canvas.draw_rect(Rect2(shield.get_center().x - 1.0, shield.position.y - 8.0, 2.0, 9.0), Stitch.GOLD)
	for patch: WovenPatch in _patches:
		patch.weave(canvas)
	for slot: StringName in _worn:
		var shield: Rect2 = _worn[slot].box
		Stitch.scroll(canvas, Rect2(shield.get_center().x - 36.0, shield.end.y + 2.0, 72.0, 13.0))
	if selected != null:
		var frame := Rect2(RIGHT + 9.0, PANELS.position.y + 9.0, 38.0, 38.0)
		Stitch.patch(canvas, frame, Color(Stitch.RARITY[selected.rarity]).darkened(0.55), Color(Stitch.RARITY[selected.rarity]))
		Stitch.outlined(canvas, _studio.picture(selected), Rect2(frame.position + Vector2(2.0, 2.0), Vector2(34.0, 34.0)))


func _refresh_bag() -> void:
	var items: Array[GearItem] = shown_items()
	for i: int in _cells.size():
		var item: GearItem = items[i] if i < items.size() else null
		_cells[i].show_item(item, hero.backpack.gain(item) if item != null else 0, _studio.picture(item) if item != null else null)
		_cells[i].chosen = item != null and item == selected
	for i: int in FILTERS.size():
		var slot: StringName = FILTERS[i][0]
		var tab: WovenPatch = _tabs[slot]
		tab.chosen = slot == filter
		tab.ground = Stitch.MADDER if tab.chosen else Stitch.BLUE
		tab.sign = Stitch.sign(FILTERS[i][2] as StringName, Stitch.LINEN if tab.chosen else Color("d6c79f"), Stitch.GOLD if tab.chosen else Color("8fb9c2"))
	_count.text = tr("bag.count").format([hero.backpack.items.size(), hero.backpack.capacity])
	_order.text = tr("bag.order").format([tr(ORDERS[order])])
	for slot: StringName in _worn:
		var item: GearItem = hero.backpack.worn.get(slot)
		_worn[slot].show_item(item, 0, _studio.picture(item) if item != null else null)
		_worn[slot].sign = null if item != null else Stitch.sign(SLOT_ICONS[slot], Color("4a6076"), Color("35495f"))
		_mottos[slot].text = item.title() if item != null else tr("bag.empty_slot")
	empty(_numbers)
	for row: Array in numbers():
		_numbers.add_child(_mark(Stitch.sign(row[1] as StringName, Stitch.BLUE, Color("8fb9c2")), 48.0))
		var name_text: Label = label(row[0] as String)
		name_text.custom_minimum_size.x = 170.0
		name_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_numbers.add_child(name_text)
		var value: Label = label(row[2] as String, &"Strong")
		value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_numbers.add_child(value)
	_fill_sheet()
	_name_actions()
	var here: int = items.find(selected)
	_keep_focus(_cells[here] if here >= 0 else null, _tabs[filter], _cells)
	_loom.again()


## La scheda dell'oggetto scelto, scritta sul lino.
func _fill_sheet() -> void:
	empty(_sheet)
	if selected == null:
		return
	var head := MarginContainer.new()
	head.add_theme_constant_override(&"margin_left", 128)
	head.custom_minimum_size.y = 128.0
	_sheet.add_child(head)
	var names := VBoxContainer.new()
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.add_theme_constant_override(&"separation", 0)
	head.add_child(names)
	var title: Label = label(selected.title(), &"Heading")
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_constant_override(&"line_spacing", -16)
	names.add_child(title)
	names.add_child(label("%s, %s" % [tr(Rarity.NAMES[selected.rarity]), tr(SLOT_NAMES[selected.slot]).to_lower()], &"Small"))
	var gap_above := Control.new()
	gap_above.custom_minimum_size.y = 10.0
	_sheet.add_child(gap_above)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override(&"h_separation", 14)
	grid.add_theme_constant_override(&"v_separation", -2)
	_sheet.add_child(grid)
	for row: Array in comparison(selected):
		var name_text: Label = label(row[0] as String)
		name_text.custom_minimum_size.x = 150.0
		grid.add_child(name_text)
		grid.add_child(label("%d%s" % [row[1], row[3]], &"Strong"))
		var gap: int = row[2]
		grid.add_child(_mark(Stitch.motif(&"better" if gap > 0 else &"worse") if gap != 0 else null, 21.0, GOOD if gap > 0 else BAD))
		grid.add_child(inked(label("%d%s" % [absi(gap), row[3]] if gap != 0 else "", &"Strong"), GOOD if gap > 0 else BAD))
	_sheet.add_child(label(tr("bag.arena") if selected.arena else tr("bag.sells").format([selected.price]), &"Small"))


static func _mark(picture: Texture2D, side: float, tone: Color = Color.WHITE) -> TextureRect:
	var node := TextureRect.new()
	node.texture = picture
	node.modulate = tone
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.custom_minimum_size = Vector2(side, side)
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node
