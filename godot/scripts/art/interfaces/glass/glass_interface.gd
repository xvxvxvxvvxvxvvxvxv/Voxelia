class_name GlassInterface
extends ArtInterface
## La Vetrata: vetro, piombo e luce. L'HUD sta nei quattro angoli; lo zaino è un rosone con l'eroe al centro
## e i 24 posti in due anelli di petali, ognuno del colore dell'oggetto che contiene.

const TEXT := Color("f4ecd8")
const SOFT := Color("b9b6cf")
const GOLD := Color("ffc861")
const GOOD := Color("8dff7a")
const BAD := Color("ff8f7d")
const RUBY := Color("d8202c")
const SAPPHIRE := Color("2456d6")
const EMERALD := Color("1f9e5a")
const AMETHYST := Color("8a3fd1")
const TOPAZ := Color("f09a1c")
const ROSE := Rect2(480.0, 50.0, 980.0, 980.0)

var _studio: ItemStudio
var _dial := ColorRect.new()
var _compass := ColorRect.new()
var _north: Label
var _life_text: Label
var _potions_text: Label
var _bag := Control.new()
var _left: Control
var _middle: Control
var _veil := ColorRect.new()
var _rose := ColorRect.new()
var _rose_glass := ShaderMaterial.new()
var _cells: Array[GlassCell] = []
var _tabs: Dictionary[StringName, GlassWindow] = {}
var _worn: Dictionary[StringName, GlassWindow] = {}
var _sheet: GlassWindow
var _sheet_text := Control.new()
var _count: Label
var _order: GlassWindow
var _numbers := HBoxContainer.new()
var _figure: SubViewport


func look() -> Theme:
	var theme := Theme.new()
	var plain := FontVariation.new()
	plain.base_font = load("res://resources/fonts/ysabeau_office.res")
	plain.variation_opentype = {"wght": 600}
	var strong: FontVariation = plain.duplicate()
	strong.variation_opentype = {"wght": 800}
	var gothic := FontVariation.new()
	gothic.base_font = load("res://resources/fonts/grenze_gotisch.res")
	gothic.variation_opentype = {"wght": 600}
	theme.default_font = plain
	theme.default_font_size = 26
	theme.set_color(&"font_color", &"Label", TEXT)
	for variant: Array in [[&"Title", gothic, 84, TEXT], [&"Heading", gothic, 46, TEXT], [&"Level", gothic, 66, GOLD], [&"Small", plain, 23, SOFT], [&"Strong", strong, 28, TEXT]]:
		var type: StringName = variant[0]
		theme.set_type_variation(type, &"Label")
		theme.set_font(&"font", type, variant[1] as Font)
		theme.set_font_size(&"font_size", type, variant[2] as int)
		theme.set_color(&"font_color", type, variant[3] as Color)
	theme.set_font(&"font", &"Button", strong)
	theme.set_font_size(&"font_size", &"Button", 25)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color"]:
		theme.set_color(state, &"Button", TEXT)
	theme.set_font(&"font", &"InputGlyph", strong)
	theme.set_color(&"cap", &"InputGlyph", Color("14162a"))
	theme.set_color(&"edge", &"InputGlyph", Color("a7a5c4"))
	theme.set_color(&"letter", &"InputGlyph", TEXT)
	return theme


func _studio_light(frame: SubViewport) -> void:
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35.0, -40.0, 0.0)
	key.light_color = Color("fff1d6")
	key.light_energy = 1.7
	frame.add_child(key)
	# La luce che arriva da dietro, attraverso il vetro.
	var back := DirectionalLight3D.new()
	back.rotation_degrees = Vector3(-20.0, 150.0, 0.0)
	back.light_color = Color("a9c4ff")
	back.light_energy = 2.4
	frame.add_child(back)
	var air := Environment.new()
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("8c95c8")
	air.ambient_light_energy = 0.75
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.tonemap_white = 3.0
	var world := WorldEnvironment.new()
	world.environment = air
	frame.add_child(world)


# ---------------------------------------------------------------- HUD, un angolo per cosa
func _build_hud() -> void:
	_studio = ItemStudio.new(256, _studio_light)
	add_child(_studio)
	_build_goal()
	var top_right: Control = _sheet_at(Vector2(1.0, 0.0), root)
	var low_left: Control = _sheet_at(Vector2(0.0, 1.0), root)
	var low_right: Control = _sheet_at(Vector2(1.0, 1.0), root)
	_round(_compass, "res://shaders/ui/glass_compass.gdshader", Rect2(1724.0, 26.0, 168.0, 168.0), top_right)
	_north = label("compass.north", &"Strong")
	_north.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_north.size = Vector2(40.0, 40.0)
	_north.add_theme_color_override(&"font_color", Color("0d1030"))
	top_right.add_child(_north)
	_round(_dial, "res://shaders/ui/glass_dial.gdshader", Rect2(28.0, 846.0, 206.0, 206.0), low_left)
	var level: Label = label(str(hero.level), &"Level")
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	place(level, Rect2(71.0, 885.0, 120.0, 120.0))
	low_left.add_child(level)
	_life_text = _shaded(label("", &"Strong"))
	_life_text.position = Vector2(246.0, 990.0)
	low_left.add_child(_life_text)
	var tones: Array[Color] = [RUBY, SAPPHIRE, TOPAZ, EMERALD]
	for i: int in SKILLS.size():
		var window := GlassWindow.new(tones[i], 58.0, false, i + 3.0)
		place(window, Rect2(1514.0 + i * 96.0, 884.0, 88.0, 138.0))
		window.setting(&"band", 9.0)
		window.setting(&"fill", 1.0)
		window.stain(tones[i], Color("101430").lerp(tones[i], 0.35))
		low_right.add_child(window)
		var sign := TextureRect.new()
		sign.texture = Pictogram.texture(SKILLS[i], TEXT, tones[i].lightened(0.55))
		sign.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sign.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		place(sign, Rect2(20.0, 50.0, 48.0, 48.0))
		window.add_child(sign)
		var key := InputGlyph.new(SKILLS[i], 32.0)
		low_right.add_child(key)
		key.center_on(Vector2(1514.0 + i * 96.0 + 44.0, 1042.0))
	_potions_text = _shaded(label("", &"Strong"))
	_potions_text.position = Vector2(1514.0 + 3 * 96.0 + 52.0, 966.0)
	low_right.add_child(_potions_text)


static func _sheet_at(point: Vector2, parent: Control) -> Control:
	var node: Control = pin(Control.new(), point)
	parent.add_child(node)
	return node


## La cosa da fare: lo stemma dice di che genere è (la corona per la storia).
func _build_goal() -> void:
	var goal: PackedStringArray = objective()
	var window := GlassWindow.new(SAPPHIRE, 0.0, false, 9.0)
	place(window, Rect2(28.0, 28.0, 540.0, 132.0))
	window.setting(&"band", 8.0)
	root.add_child(window)
	var crest := GlassWindow.new(RUBY, 0.0, false, 21.0)
	crest.setting(&"band", 6.0)
	crest.stain(RUBY, Color("4a0a16"))
	place(crest, Rect2(22.0, 22.0, 88.0, 88.0))
	crest.add_child(_sign(&"crown", Rect2(18.0, 16.0, 52.0, 52.0), GOLD, Color("ffe9b0")))
	window.add_child(crest)
	var chapter: Label = label(goal[0], &"Small")
	chapter.position = Vector2(128.0, 16.0)
	window.add_child(chapter)
	var body: Label = label(goal[1])
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_constant_override(&"line_spacing", -4)
	place(body, Rect2(128.0, 44.0, 392.0, 70.0))
	window.add_child(body)


func _round(node: ColorRect, shader: String, box: Rect2, parent: Control) -> void:
	var glass := ShaderMaterial.new()
	glass.shader = load(shader)
	glass.set_shader_parameter(&"side", box.size.x)
	node.material = glass
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(node, box)
	parent.add_child(node)


static func _shaded(node: Label) -> Label:
	node.add_theme_color_override(&"font_shadow_color", Color(0.01, 0.01, 0.04, 0.95))
	node.add_theme_constant_override(&"shadow_outline_size", 9)
	node.add_theme_constant_override(&"shadow_offset_y", 1)
	return node


func _refresh_hud() -> void:
	var glass := _dial.material as ShaderMaterial
	glass.set_shader_parameter(&"life", hero.life / float(hero.life_max()))
	glass.set_shader_parameter(&"stamina", hero.stamina / float(hero.stamina_max))
	_life_text.text = "%d / %d" % [hero.life, hero.life_max()]
	_potions_text.text = str(hero.potions)


func _process(_delta: float) -> void:
	var glass := _compass.material as ShaderMaterial
	var yaw: float = deg_to_rad(stage.camera.yaw)
	var toward: Vector3 = stage.goal - stage.hero.position
	# In alto c'è la direzione in cui guarda la telecamera; gli angoli crescono in senso orario.
	glass.set_shader_parameter(&"north", yaw)
	glass.set_shader_parameter(&"goal", atan2(toward.x, -toward.z) + yaw)
	_north.position = _compass.position + _compass.size * 0.5 + Vector2(sin(yaw), -cos(yaw)) * 52.0 - Vector2(20.0, 20.0)


# ---------------------------------------------------------------- zaino
func _build_bag() -> void:
	_bag.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_bag)
	root.move_child(_bag, 0)
	_veil.color = Color(0.015, 0.018, 0.06, 0.78)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bag.add_child(_veil)
	_left = _sheet_at(Vector2(0.0, 0.5), _bag)
	_middle = _sheet_at(Vector2(0.5, 0.5), _bag)
	var right: Control = _sheet_at(Vector2(1.0, 0.5), _bag)
	_rose_glass.shader = load("res://shaders/ui/glass_rose.gdshader")
	_rose_glass.set_shader_parameter(&"side", ROSE.size.x)
	_rose.material = _rose_glass
	_rose.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(_rose, ROSE)
	_middle.add_child(_rose)
	_build_figure()
	for i: int in 24:
		var first: bool = i < 8
		var turn: float = TAU * (i / 8.0 if first else (i - 8) / 16.0)
		var side: float = 118.0 if first else 112.0
		var cell := GlassCell.new(side)
		cell.position = ROSE.get_center() + Vector2(sin(turn), -cos(turn)) * ROSE.size.x * 0.5 * (0.528 if first else 0.818) - Vector2.ONE * side * 0.5
		cell.pressed.connect(func() -> void:
			if cell.item != null:
				choose(cell.item))
		cell.focus_entered.connect(func() -> void: _rose_glass.set_shader_parameter(&"focused", i))
		cell.focus_exited.connect(func() -> void: _rose_glass.set_shader_parameter(&"focused", -1))
		_middle.add_child(cell)
		_cells.append(cell)
	_count = label("", &"Strong")
	var heading: HBoxContainer = headline(label("Zaino", &"Title"), _count, 12)
	heading.position = Vector2(40.0, 158.0)
	_left.add_child(heading)
	_build_worn()
	place(_numbers, Rect2(40.0, 780.0, 400.0, 40.0))
	_numbers.alignment = BoxContainer.ALIGNMENT_CENTER
	_numbers.add_theme_constant_override(&"separation", 6)
	_left.add_child(_numbers)
	_build_tabs()
	_sheet = GlassWindow.new(TOPAZ, 236.0, false, 14.0)
	place(_sheet, Rect2(1494.0, 206.0, 392.0, 656.0))
	right.add_child(_sheet)
	_sheet_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(_sheet_text)
	wear_button = _button("", RUBY, Rect2(46.0, 512.0, 300.0, 54.0), wear_selected)
	_sheet.add_child(wear_button)
	lock_button = _button("", SAPPHIRE, Rect2(46.0, 574.0, 300.0, 54.0), toggle_lock)
	_sheet.add_child(lock_button)


## L'eroe dentro la raggiera, illuminato da dietro.
func _build_figure() -> void:
	_figure = SubViewport.new()
	_figure.size = Vector2i(440, 440)
	_figure.own_world_3d = true
	_figure.transparent_bg = true
	_figure.msaa_3d = Viewport.MSAA_4X
	_studio_light(_figure)
	var model := VoxelFigure.new(VoxelModel.named("personaggi/eroe"), 7)
	model.rotation.y = 0.32
	_figure.add_child(model)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.62
	camera.position = Vector3(0.0, 2.0, 8.0)
	_figure.add_child(camera)
	camera.look_at_from_position(Vector3(0.0, 2.4, 8.0), Vector3(0.0, 0.98, 0.0))
	_bag.add_child(_figure)
	var view := TextureRect.new()
	view.texture = _figure.get_texture()
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	place(view, Rect2(ROSE.get_center() - Vector2(164.0, 172.0), Vector2(328.0, 328.0)))
	_middle.add_child(view)


func _build_worn() -> void:
	for i: int in GearItem.SLOTS.size():
		var slot: StringName = [&"h", &"w", &"c", &"s"][i]
		var window := GlassWindow.new(SAPPHIRE, 106.0, true, i + 30.0)
		place(window, Rect2(40.0 + (i % 2) * 206.0, 266.0 + floori(i / 2.0) * 256.0, 194.0, 246.0))
		window.setting(&"band", 13.0)
		window.pressed.connect(func() -> void:
			if hero.backpack.worn.get(slot) != null:
				choose(hero.backpack.worn[slot]))
		_left.add_child(window)
		_worn[slot] = window


## I filtri: cinque occhi di vetro sul bordo del rosone.
func _build_tabs() -> void:
	for i: int in FILTERS.size():
		var turn: float = deg_to_rad(-60.0 + i * 8.2)
		var side: float = 66.0
		var tab := GlassWindow.new(AMETHYST, 40.0, true, i + 50.0)
		tab.setting(&"band", 6.0)
		place(tab, Rect2(ROSE.get_center() + Vector2(sin(turn), -cos(turn)) * 540.0 - Vector2.ONE * side * 0.5, Vector2(side, side + 6.0)))
		tab.tooltip_text = tr(FILTERS[i][1] as String)
		tab.pressed.connect(set_filter.bind(FILTERS[i][0] as StringName))
		tab.add_child(_sign(FILTERS[i][2] as StringName, Rect2(17.0, 22.0, 32.0, 32.0), TEXT, GOLD))
		_middle.add_child(tab)
		_tabs[FILTERS[i][0] as StringName] = tab
	_order = _button("", AMETHYST, Rect2(1236.0, 40.0, 330.0, 54.0), next_order)
	_middle.add_child(_order)
	var close: GlassWindow = _button("Chiudi", SAPPHIRE, Rect2(1290.0, 926.0, 190.0, 54.0), toggle_bag)
	_middle.add_child(close)
	var key := InputGlyph.new(&"ui_cancel", 32.0)
	close.add_child(key)
	key.center_on(Vector2(0.0, 2.0))
	_middle.add_child(_button("bag.wear_best", EMERALD, Rect2(250.0, 926.0, 300.0, 54.0), wear_best))


static func _sign(icon: StringName, box: Rect2, fill: Color, light: Color) -> TextureRect:
	var node := TextureRect.new()
	node.texture = Pictogram.texture(icon, fill, light)
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(node, box)
	return node


static func _button(text_key: String, tone: Color, box: Rect2, action: Callable) -> GlassWindow:
	var button := GlassWindow.new(tone, 0.0, true, box.position.x)
	button.setting(&"band", 5.0)
	button.stain(tone, Color("0d1024").lerp(tone, 0.35))
	button.text = text_key
	button.pressed.connect(action)
	place(button, box)
	return button


func _show_bag(open: bool, at_once: bool) -> void:
	_figure.render_target_update_mode = SubViewport.UPDATE_ALWAYS if open else SubViewport.UPDATE_DISABLED
	if at_once:
		_bag.visible = open
		_lit(1.0 if open else 0.0)
		return
	_bag.visible = true
	var move: Tween = create_tween()
	move.tween_method(_lit, 0.0 if open else 1.0, 1.0 if open else 0.0, 0.5 if open else 0.22)
	if not open:
		move.tween_callback(_bag.hide)


## Il rosone si accende dal centro verso fuori, come quando esce il sole.
func _lit(amount: float) -> void:
	_rose_glass.set_shader_parameter(&"rise", amount)
	_bag.modulate.a = clampf(amount * 3.0, 0.0, 1.0)


func _refresh_bag() -> void:
	var items: Array[GearItem] = shown_items()
	var stains: PackedVector4Array = []
	for i: int in _cells.size():
		var item: GearItem = items[i] if i < items.size() else null
		_cells[i].show_item(item, hero.backpack.gain(item) if item != null else 0, _studio.picture(item) if item != null else null)
		var tone := Color(GlassCell.TONES[item.rarity]) if item != null else Color.BLACK
		stains.append(Vector4(tone.r, tone.g, tone.b, 1.0 if item != null else 0.0))
	_rose_glass.set_shader_parameter(&"cells", stains)
	var here: int = items.find(selected)
	_rose_glass.set_shader_parameter(&"chosen", here)
	for slot: StringName in _tabs:
		_tabs[slot].stain(TOPAZ if slot == filter else AMETHYST, Color("5a3208") if slot == filter else Color("1a0f33"))
	_count.text = tr("bag.count").format([hero.backpack.items.size(), hero.backpack.capacity])
	_order.text = tr("bag.order").format([tr(ORDERS[order])])
	for slot: StringName in _worn:
		_fill_worn(slot)
	empty(_numbers)
	for row: Array in numbers():
		var sign: TextureRect = _sign(row[1] as StringName, Rect2(0.0, 0.0, 30.0, 30.0), SOFT, Color("6b6894"))
		sign.custom_minimum_size = Vector2(30.0, 30.0)
		sign.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sign.tooltip_text = tr(row[0] as String)
		_numbers.add_child(sign)
		var value: Label = label("%s  " % row[2], &"Strong")
		_numbers.add_child(value)
	_fill_sheet()
	_name_actions()
	_keep_focus(_cells[here] if here >= 0 else null, _tabs[filter], _cells)


func _fill_worn(slot: StringName) -> void:
	var window: GlassWindow = _worn[slot]
	window.clear()
	var item: GearItem = hero.backpack.worn.get(slot)
	window.focus_mode = Control.FOCUS_ALL if item != null else Control.FOCUS_NONE
	if item == null:
		window.stain(Color("38406b"), Color("0a0c1c"))
		window.add_child(_sign(SLOT_ICONS[slot], Rect2(57.0, 58.0, 80.0, 80.0), Color(SOFT, 0.35), Color(SOFT, 0.15)))
	else:
		window.stain(Color(GlassCell.TONES[item.rarity]))
		var picture := TextureRect.new()
		picture.texture = _studio.picture(item)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place(picture, Rect2(41.0, 28.0, 112.0, 112.0))
		window.add_child(picture)
	var title: Label = label(item.title() if item != null else SLOT_NAMES[slot], &"")
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_constant_override(&"line_spacing", -7)
	place(title, Rect2(20.0, 132.0, 154.0, 60.0))
	window.add_child(title)
	var power: Label = label("bag.empty_slot" if item == null else "%s %d" % [tr("Attacco" if slot == GearItem.WEAPON else "Difesa"), item.power()], &"Small")
	power.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place(power, Rect2(18.0, 198.0, 158.0, 28.0))
	window.add_child(power)


## La scheda dell'oggetto scelto e, sotto, i numeri dell'eroe.
func _fill_sheet() -> void:
	empty(_sheet_text)
	if selected == null:
		return
	_sheet.stain(Color(GlassCell.TONES[selected.rarity]))
	var picture := TextureRect.new()
	picture.texture = _studio.picture(selected)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(picture, Rect2(121.0, 42.0, 150.0, 150.0))
	_sheet_text.add_child(picture)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 2)
	place(column, Rect2(42.0, 186.0, 308.0, 320.0))
	_sheet_text.add_child(column)
	var title: Label = label(selected.title(), &"Heading")
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_constant_override(&"line_spacing", -16)
	title.custom_minimum_size.x = 308.0
	column.add_child(title)
	var kind: Label = inked(label("%s, %s" % [tr(Rarity.NAMES[selected.rarity]), tr(SLOT_NAMES[selected.slot]).to_lower()]), Color(GlassCell.TONES[selected.rarity]).lightened(0.25))
	kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(kind)
	column.add_child(_gap(8.0))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override(&"h_separation", 14)
	column.add_child(grid)
	for row: Array in comparison(selected):
		grid.add_child(label(row[0] as String))
		grid.add_child(label("%d%s" % [row[1], row[3]], &"Strong"))
		var gap: int = row[2]
		var tone: Color = GOOD if gap > 0 else BAD
		grid.add_child(TrendMark.new(gap, tone))
		grid.add_child(inked(label("%d%s" % [absi(gap), row[3]] if gap != 0 else "", &"Strong"), tone))
	column.add_child(_gap(4.0))
	var price: Label = label(tr("bag.arena") if selected.arena else tr("bag.sells").format([selected.price]), &"Small")
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(price)


static func _gap(tall: float) -> Control:
	var node := Control.new()
	node.custom_minimum_size.y = tall
	return node
