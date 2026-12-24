class_name WorkshopInterface
extends ArtInterface
## La Bottega: l'interfaccia è fatta di oggetti appoggiati sul banco. Lo zaino è il vassoio dei pezzi, l'eroe resta nel
## plastico e dai cartellini partono i fili rossi verso quello che indossa.

const BENCH := Rect2(940.0, 0.0, 980.0, 1080.0)
const INK := WorkshopTheme.INK
const SOFT_INK := WorkshopTheme.SOFT_INK
const GOOD := Color("2f6b2c")
const BAD := Color("a5301f")
const BOARD := Rect2(24.0, 884.0, 900.0, 190.0)

var _board: WorkshopBoard
var _board_view := TextureRect.new()
var _compass := WorkshopCompass.new(176)
var _life_text: Label
var _potions_text: Label
var _level_text: Label
var _bag := Control.new()
var _threads := Control.new()
var _bench: WorkshopBench
var _wells: Array[WorkshopWell] = []
var _tabs: Dictionary[StringName, Button] = {}
var _tags: Dictionary[StringName, KraftSheet] = {}
var _count: Label
var _order: Button
var _card := KraftSheet.new()
var _card_text := Control.new()
var _stats := KraftSheet.new(Color("c79c66"))
var _studio: ItemStudio
var _slide: float = 0.0


func look() -> Theme:
	return WorkshopTheme.make()


## Lo stesso tema per le schermate che non hanno né eroe né plastico.
static func craft_theme() -> Theme:
	return WorkshopTheme.make()


# ---------------------------------------------------------------- HUD
func _build_hud() -> void:
	_studio = ItemStudio.new(256, _studio_light)
	add_child(_studio)
	root.add_child(_compass)
	var dial := TextureRect.new()
	dial.texture = _compass.get_texture()
	place(dial, Rect2(28.0, 22.0, 176.0, 176.0))
	root.add_child(dial)
	var goal: PackedStringArray = objective()
	var tag := KraftSheet.new(KraftSheet.KRAFT, true)
	place(tag, Rect2(214.0, 52.0, 500.0, 116.0))
	tag.rotation = deg_to_rad(-0.8)
	root.add_child(tag)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override(&"separation", -1)
	place(lines, Rect2(44.0, 10.0, 440.0, 96.0))
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	tag.add_child(lines)
	lines.add_child(label(goal[0], &"Small"))
	var body: Label = label(goal[1], &"Ink")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_constant_override(&"line_spacing", -3)
	lines.add_child(body)
	_board = WorkshopBoard.new(Vector2i(BOARD.size))
	root.add_child(_board)
	_board_view.texture = _board.get_texture()
	_board_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(_board_view, BOARD)
	var low: Control = pin(Control.new(), Vector2(0.0, 1.0))
	root.add_child(low)
	low.add_child(_board_view)
	_level_text = inked(label(str(hero.level), &"Big"), INK)
	_center(_level_text, _board.spot(WorkshopBoard.level_spot() + Vector3(0.0, 0.22, 0.0)))
	var side: Vector2 = _board.spot(Vector3(-9.95, 0.3, -1.6))
	_life_text = label("", &"Number")
	_life_text.position = Vector2(side.x, side.y - 40.0)
	_life_text.add_theme_color_override(&"font_shadow_color", Color(0.1, 0.05, 0.02, 0.9))
	_life_text.add_theme_constant_override(&"shadow_offset_y", 2)
	_life_text.add_theme_constant_override(&"shadow_outline_size", 8)
	_board_view.add_child(_life_text)
	for skill: StringName in SKILLS:
		var key := InputGlyph.new(skill, 34.0)
		_board_view.add_child(key)
		key.center_on(_board.token_spot(skill) + Vector2(0.0, 7.0))
	_potions_text = label("", &"Number")
	_potions_text.add_theme_color_override(&"font_shadow_color", Color(0.1, 0.05, 0.02, 0.9))
	_potions_text.add_theme_constant_override(&"shadow_outline_size", 10)
	_potions_text.position = _board.token_spot(&"potion") + Vector2(20.0, -96.0)
	_board_view.add_child(_potions_text)


func _center(node: Label, at: Vector2) -> void:
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	place(node, Rect2(at - Vector2(50.0, 30.0), Vector2(100.0, 60.0)))
	_board_view.add_child(node)


func _refresh_hud() -> void:
	_board.show_bars(hero.life / float(hero.life_max()), hero.stamina / hero.stamina_max())
	_life_text.text = "%d / %d" % [hero.life, hero.life_max()]
	_potions_text.text = str(hero.potions)
	_level_text.text = str(hero.level)


func _studio_light(frame: SubViewport) -> void:
	WorkshopCraft.light_up(frame)
	frame.transparent_bg = true


# ---------------------------------------------------------------- zaino
func _build_bag() -> void:
	# L'eroe è inquadrato rispetto al centro della finestra: i cartellini stanno fermi con lui.
	root.add_child(pin(_threads, Vector2(0.5, 0.5)))
	_threads.draw.connect(_draw_threads)
	for i: int in GearItem.SLOTS.size():
		var slot: StringName = [&"h", &"w", &"c", &"s"][i]
		var tag := KraftSheet.new(KraftSheet.KRAFT, true)
		place(tag, Rect2(622.0, 232.0 + i * 122.0, 290.0, 104.0))
		tag.rotation = deg_to_rad([0.9, -0.7, 0.5, -1.0][i] as float)
		_threads.add_child(tag)
		_tags[slot] = tag
	place(_stats, Rect2(630.0, 730.0, 274.0, 176.0))
	_threads.add_child(_stats)
	_bag.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	root.add_child(_bag)
	_bench = WorkshopBench.new(Vector2i(BENCH.size))
	_bag.add_child(_bench)
	var shade := TextureRect.new()
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = [Color(0.06, 0.03, 0.02, 0.0), Color(0.06, 0.03, 0.02, 0.6)]
	shade.texture = fade
	_bag.add_child(shade)
	_strip(shade, -46.0, 0.0)
	var top := TextureRect.new()
	top.texture = _bench.get_texture()
	top.mouse_filter = Control.MOUSE_FILTER_STOP
	top.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bag.add_child(top)
	_strip(top, 0.0, BENCH.size.x)
	var lip := ColorRect.new()
	lip.color = Color("8a5f42")
	_bag.add_child(lip)
	_strip(lip, 0.0, 5.0)
	_count = label("", &"Number")
	var heading: HBoxContainer = headline(label("Zaino", &"Title"), _count, 28)
	heading.position = Vector2(44.0, 18.0)
	_bag.add_child(heading)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override(&"separation", 10)
	place(tabs, Rect2(560.0, 26.0, 376.0, 62.0))
	tabs.alignment = BoxContainer.ALIGNMENT_END
	_bag.add_child(tabs)
	for entry: Array in FILTERS:
		var tab := Button.new()
		tab.custom_minimum_size = Vector2(66.0, 62.0)
		tab.theme_type_variation = &"Tab"
		tab.tooltip_text = tr(entry[1] as String)
		tab.icon = Pictogram.texture(entry[2] as StringName, INK, Color("8a6238"))
		tab.expand_icon = true
		tab.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tab.pressed.connect(set_filter.bind(entry[0] as StringName))
		tabs.add_child(tab)
		_tabs[entry[0] as StringName] = tab
	for i: int in hero.backpack.capacity:
		var well := WorkshopWell.new()
		well.pressed.connect(func() -> void:
			if well.item != null:
				choose(well.item))
		_bag.add_child(well)
		_wells.append(well)
	var low: Control = pin(Control.new(), Vector2(0.0, 1.0))
	_bag.add_child(low)
	place(_card, Rect2(44.0, 764.0, 892.0, 208.0))
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	low.add_child(_card)
	_card_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(_card_text)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override(&"separation", 12)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	place(actions, Rect2(676.0, 14.0, 196.0, 180.0))
	_card.add_child(actions)
	wear_button = Button.new()
	wear_button.theme_type_variation = &"Primary"
	wear_button.pressed.connect(wear_selected)
	actions.add_child(wear_button)
	lock_button = Button.new()
	lock_button.pressed.connect(toggle_lock)
	actions.add_child(lock_button)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 14)
	place(foot, Rect2(44.0, 994.0, 892.0, 60.0))
	low.add_child(foot)
	var best := Button.new()
	best.text = "bag.wear_best"
	best.pressed.connect(wear_best)
	foot.add_child(best)
	_order = Button.new()
	_order.theme_type_variation = &"Quiet"
	_order.pressed.connect(next_order)
	foot.add_child(_order)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(gap)
	var close := Button.new()
	close.theme_type_variation = &"Quiet"
	close.text = "Chiudi"
	close.pressed.connect(toggle_bag)
	var key := InputGlyph.new(&"ui_cancel", 40.0)
	key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(key)
	foot.add_child(close)
	_bag.resized.connect(_fit_bench)
	_fit_bench()


## Una striscia del banco alta come la finestra, da [param from] a [param to].
static func _strip(node: Control, from: float, to: float) -> void:
	node.set_anchor_and_offset(SIDE_LEFT, 0.0, from)
	node.set_anchor_and_offset(SIDE_RIGHT, 0.0, to)
	node.set_anchor_and_offset(SIDE_TOP, 0.0, 0.0)
	node.set_anchor_and_offset(SIDE_BOTTOM, 1.0, 0.0)


## Il banco è alto quanto la finestra, e le vaschette stanno dove le fa vedere la sua telecamera.
func _fit_bench() -> void:
	_bench.size = Vector2i(int(BENCH.size.x), maxi(int(BENCH.size.y), ceili(_bag.size.y)))
	for i: int in _wells.size():
		place(_wells[i], _bench.well_rect(i))


func _show_bag(open: bool, at_once: bool) -> void:
	WorkshopDirection.look_closer(stage, open, at_once)
	var target: float = 1.0 if open else 0.0
	if at_once:
		_slide = target
		_slid(_slide)
		return
	_slid(_slide)
	var move: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	move.tween_method(_slid, _slide, target, 0.45)


func _slid(amount: float) -> void:
	_slide = amount
	var out: float = (BENCH.size.x + 60.0) * (1.0 - amount)
	_bag.offset_left = out - BENCH.size.x
	_bag.offset_right = out
	# Visibile appena si apre, anche se è ancora fuori dallo schermo: a quello che non si vede il motore toglie il focus.
	_bag.visible = bag_open or amount > 0.01
	_threads.modulate.a = clampf(amount * 2.0 - 1.0, 0.0, 1.0)
	_threads.visible = amount > 0.5
	_bench.render_target_update_mode = SubViewport.UPDATE_ALWAYS if _bag.visible else SubViewport.UPDATE_DISABLED


func _refresh_bag() -> void:
	var items: Array[GearItem] = shown_items()
	_bench.lay(items, items.find(selected))
	for i: int in _wells.size():
		var item: GearItem = items[i] if i < items.size() else null
		_wells[i].show_item(item, hero.backpack.gain(item) if item != null else 0, item != null and item == selected)
		_wells[i].focus_mode = Control.FOCUS_ALL if item != null else Control.FOCUS_NONE
	for slot: StringName in _tabs:
		_tabs[slot].theme_type_variation = &"TabOn" if slot == filter else &"Tab"
	_count.text = tr("bag.count").format([hero.backpack.items.size(), hero.backpack.capacity])
	_order.text = tr("bag.order").format([tr(ORDERS[order])])
	for slot: StringName in _tags:
		_fill_tag(slot)
	_fill_stats()
	_fill_card()
	_name_actions()
	var here: int = items.find(selected)
	_keep_focus(_wells[here] if here >= 0 else null, _tabs[filter], _wells)


func _clear(node: Control) -> void:
	for child: Node in node.get_children().slice(2):
		child.free()


func _fill_tag(slot: StringName) -> void:
	var tag: KraftSheet = _tags[slot]
	_clear(tag)
	var item: GearItem = hero.backpack.worn.get(slot)
	var name_text: Label = label(item.title() if item != null else SLOT_NAMES[slot], &"InkStrong" if item != null else &"Ink")
	name_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_text.add_theme_constant_override(&"line_spacing", -6)
	if item == null:
		place(name_text, Rect2(126.0, 14.0, 150.0, 40.0))
		var empty: Label = label("bag.empty_slot", &"Small")
		empty.position = Vector2(126.0, 50.0)
		tag.add_child(empty)
		var ghost := TextureRect.new()
		ghost.texture = Pictogram.texture(SLOT_ICONS[slot], Color(INK, 0.35), Color(INK, 0.15))
		ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		place(ghost, Rect2(46.0, 20.0, 64.0, 64.0))
		tag.add_child(ghost)
	else:
		place(name_text, Rect2(126.0, 6.0, 156.0, 60.0))
		var power: Label = label("%s %d" % [tr("Attacco" if slot == GearItem.WEAPON else "Difesa"), item.power()], &"Small")
		power.position = Vector2(126.0, 66.0)
		tag.add_child(power)
		var picture := TextureRect.new()
		picture.texture = _studio.picture(item)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		place(picture, Rect2(32.0, 6.0, 92.0, 92.0))
		tag.add_child(picture)
	tag.add_child(name_text)


func _fill_stats() -> void:
	_clear(_stats)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override(&"h_separation", 14)
	grid.add_theme_constant_override(&"v_separation", -1)
	place(grid, Rect2(24.0, 12.0, 230.0, 150.0))
	for row: Array in numbers():
		grid.add_child(_icon(row[1] as StringName, 30.0))
		var what: Label = label(row[0] as String, &"Ink")
		what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(what)
		var value: Label = label(row[2] as String, &"InkStrong")
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(value)
	_stats.add_child(grid)


static func _icon(icon: StringName, side: float) -> TextureRect:
	var node := TextureRect.new()
	node.texture = Pictogram.texture(icon, INK, Color("9a6d40"))
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.custom_minimum_size = Vector2(side, side)
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return node


func _fill_card() -> void:
	empty(_card_text)
	if selected == null:
		var nothing: Label = label("bag.nothing_here", &"Ink")
		nothing.position = Vector2(32.0, 80.0)
		_card_text.add_child(nothing)
		return
	var title: Label = label(selected.title(), &"Heading")
	title.position = Vector2(30.0, 18.0)
	_card_text.add_child(title)
	var kind: Label = label("%s, %s" % [tr(Rarity.NAMES[selected.rarity]), tr(SLOT_NAMES[selected.slot]).to_lower()], &"Ink")
	kind.position = Vector2(60.0, 62.0)
	_card_text.add_child(kind)
	var mark := Polygon2D.new()
	mark.polygon = Rarity.shape(selected.rarity, Vector2(42.0, 80.0), 10.0)
	mark.color = Color("b5661a") if selected.rarity == 3 else [Color("6b5a48"), Color("1f5f93"), Color("6f3a9c"), Color("b5661a"), Color("a52a35")][selected.rarity] as Color
	_card_text.add_child(mark)
	var price: Label = label(tr("bag.arena") if selected.arena else tr("bag.sells").format([selected.price]), &"Small")
	price.position = Vector2(32.0, 156.0)
	_card_text.add_child(price)
	if selected.locked:
		var lock: TextureRect = _icon(&"lock", 28.0)
		lock.position = Vector2(30.0, 116.0)
		_card_text.add_child(lock)
		var locked: Label = label("bag.is_locked", &"Small")
		locked.position = Vector2(66.0, 116.0)
		_card_text.add_child(locked)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override(&"h_separation", 16)
	grid.add_theme_constant_override(&"v_separation", 4)
	place(grid, Rect2(400.0, 22.0, 320.0, 150.0))
	for row: Array in comparison(selected):
		grid.add_child(label(row[0] as String, &"Ink"))
		grid.add_child(label("%d%s" % [row[1], row[3]], &"InkStrong"))
		var gap: int = row[2]
		var tone: Color = GOOD if gap > 0 else BAD
		grid.add_child(TrendMark.new(gap, tone))
		grid.add_child(inked(label("%d%s" % [absi(gap), row[3]] if gap != 0 else "", &"InkStrong"), tone))
	_card_text.add_child(grid)


# ---------------------------------------------------------------- fili
func _process(_delta: float) -> void:
	_compass.point(deg_to_rad(stage.camera.yaw), stage.goal - stage.hero.position)
	if _threads.visible:
		_threads.queue_redraw()


## Un filo rosso da ogni cartellino al pezzo che descrive, con uno spillo d'ottone in fondo.
func _draw_threads() -> void:
	const PARTS: Dictionary[StringName, Array] = {&"h": [FigurePose.Part.HEAD, Vector3(0.12, 0.42, 0.0)], &"c": [FigurePose.Part.BODY, Vector3(0.16, 0.3, 0.16)], &"w": [FigurePose.Part.HELD_RIGHT, Vector3(0.0, 0.3, 0.0)], &"s": [FigurePose.Part.HELD_LEFT, Vector3(0.1, 0.1, 0.16)]}
	for slot: StringName in _tags:
		var part: Node3D = stage.hero.part(PARTS[slot][0] as FigurePose.Part)
		if part == null:
			continue
		var end: Vector2 = stage.camera.unproject_position(part.global_transform * (PARTS[slot][1] as Vector3)) / _pixel_ratio() - _threads.position
		var start: Vector2 = _tags[slot].position + Vector2(20.0, 52.0)
		WorkshopThread.draw(_threads, start, end)


## Il 3D si misura in pixel veri, l'interfaccia in pixel di progetto.
func _pixel_ratio() -> Vector2:
	return get_viewport().get_visible_rect().size / root.size if root.size.x > 0.0 else Vector2.ONE
