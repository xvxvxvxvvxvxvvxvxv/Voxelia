extends TestCase
## Lo zaino usato con tasti e clic veri: quello più grande del vassoio, gettare, distruggere.

var hand: RealHand
var stage: ArtStage
var bag: WorkshopInterface
var thrown: Array[GearItem] = []


func before_each() -> void:
	thrown.clear()
	hand = RealHand.new()
	add_child(hand)
	stage = ArtStage.new(ArtStage.DUNGEON)
	add_child(stage)


func _open(count: int, room: int) -> void:
	var hero: HeroSheet = HeroSheet.sample()
	var stock: Array[GearItem] = hero.backpack.items.duplicate()
	hero.backpack.items.clear()
	hero.backpack.capacity = room
	for i: int in count:
		var item: GearItem = stock[i % stock.size()].duplicate()
		item.name = "%s %d" % [item.name, i]
		item.locked = false
		hero.backpack.items.append(item)
	bag = WorkshopDirection.new().interface(hero, stage)
	bag.throw_down = func(item: GearItem) -> void:
		thrown.append(item)
		hero.backpack.items.erase(item)
		hero.backpack.emit_changed()
	add_child(bag)
	bag.toggle_bag()
	await create_tween().tween_interval(0.6).finished


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _seen() -> Array[GearItem]:
	var seen: Array[GearItem] = []
	for well: WorkshopWell in bag.wells:
		if well.item != null:
			seen.append(well.item)
	return seen


func test_con_uno_zaino_grande_si_arriva_all_ultimo_oggetto() -> void:
	await _open(45, 48)
	assert_eq(bag.wells.size(), 24, "le vaschette sono quelle del vassoio")
	assert_true(bag.bar.visible)
	bag.choose(bag.shown_items()[0])
	bag.wells[0].grab_focus()
	for i: int in 7:
		await hand.key(KEY_DOWN)
	assert_true(bag.shown_items()[-1] in _seen(), "scendendo si scorre fino in fondo")
	assert_true(_focus() is WorkshopWell and (_focus() as WorkshopWell).item != null, "il focus sta su un oggetto: %s" % _focus())
	assert_eq((_focus() as WorkshopWell).item, bag.shown_items()[42], "nella stessa colonna")
	await hand.key(KEY_ENTER)
	assert_eq(bag.selected, bag.shown_items()[42])
	for i: int in 7:
		await hand.key(KEY_UP)
	assert_eq((_focus() as WorkshopWell).item, bag.shown_items()[0], "e si torna su")


func test_con_la_rotella_si_scorre_e_scegliendo_si_vede() -> void:
	await _open(40, 48)
	bag.choose(bag.shown_items()[0])
	await hand.wheel(bag.wells[8], true)
	await wait_frames(2)
	assert_eq(_seen()[0], bag.shown_items()[6], "una fila più giù")
	bag.choose(bag.shown_items()[-1])
	assert_true(bag.selected in _seen(), "quello scelto si vede sempre")


func test_uno_zaino_piccolo_non_si_scorre() -> void:
	await _open(24, 24)
	assert_false(bag.bar.visible)
	assert_eq(_seen().size(), 24)


func test_gettando_si_passa_a_quello_accanto() -> void:
	await _open(5, 24)
	bag.choose(bag.shown_items()[1])
	var item: GearItem = bag.selected
	var next: GearItem = bag.shown_items()[2]
	await hand.click(bag.drop_button)
	assert_eq(thrown, [item] as Array[GearItem])
	assert_eq(bag.selected, next)
	bag.toggle_lock()
	assert_true(bag.drop_button.disabled and bag.destroy_button.disabled, "bloccato: prima si sblocca")


func test_distruggere_chiede_conferma() -> void:
	await _open(5, 24)
	bag.choose(bag.shown_items()[0])
	var item: GearItem = bag.selected
	await hand.click(bag.destroy_button)
	assert_true(item in bag.hero.backpack.items, "il primo clic chiede soltanto")
	bag.choose(bag.shown_items()[1])
	bag.choose(item)
	await wait_frames(2)
	await hand.click(bag.destroy_button)
	assert_true(item in bag.hero.backpack.items, "cambiando oggetto si ricomincia")
	await hand.click(bag.destroy_button)
	assert_false(item in bag.hero.backpack.items)
	assert_empty(thrown)


func test_quello_dell_arena_si_puo_solo_distruggere() -> void:
	await _open(3, 24)
	bag.selected.arena = true
	bag.choose(bag.selected)
	assert_true(bag.drop_button.disabled)
	assert_false(bag.destroy_button.disabled)


func test_quello_indossato_non_si_getta() -> void:
	await _open(3, 24)
	bag.wear_selected()
	assert_false(bag.drop_button.visible or bag.destroy_button.visible)


## L'oggetto con il nome più lungo di ogni tipo, nella lingua in uso.
static func _wordy(slot: StringName) -> GearItem:
	var loot := LootTable.new(SeededRandom.new(7))
	var longest: GearItem = null
	for i: int in 400:
		var item: GearItem = loot.gear(20, LootTable.EPIC, slot)
		item.upgrade = 5
		if longest == null or item.title().length() > longest.title().length():
			longest = item
	longest.critical = 12
	longest.life = 120
	return longest


## Con le scritte grandi e i nomi lunghi niente si copre, finisce sotto un bottone o esce dal suo foglio.
func test_a_ogni_grandezza_tutto_si_legge() -> void:
	var problems: Array = []
	var before: float = Settings.current.text_scale
	var locale: String = TranslationServer.get_locale()
	for language: String in ["it", "en"]:
		TranslationServer.set_locale(language)
		for scale: float in [0.8, 1.0, 1.2, 1.4, 1.6]:
			Settings.current.text_scale = scale
			var hero: HeroSheet = HeroSheet.sample()
			for slot: StringName in GearItem.SLOTS:
				hero.backpack.worn[slot] = _wordy(slot)
			var picked: GearItem = _wordy(&"c")
			picked.locked = true
			hero.backpack.items.append(picked)
			var interface: WorkshopInterface = WorkshopDirection.new().interface(hero, stage)
			interface.throw_down = func(_item: GearItem) -> void: pass
			interface.bag_open = true
			add_child(interface)
			interface.choose(picked)
			await wait_frames(3)
			problems.append_array(_clashes(interface.root).map(func(what: String) -> String: return "%s %d%%: %s" % [language, scale * 100.0, what]))
			interface.free()
	Settings.current.text_scale = before
	TranslationServer.set_locale(locale)
	assert_empty(problems)


static func _clashes(root: Control) -> Array:
	var found: Array = []
	var labels: Array[Label] = []
	for node: Node in root.find_children("*", "Label", true, false):
		if (node as Label).is_visible_in_tree() and _ink(node as Label).has_area():
			labels.append(node)
	for one: Label in labels:
		var ink: Rect2 = _ink(one)
		for other: Label in labels:
			if one.get_instance_id() < other.get_instance_id() and ink.intersects(_ink(other)):
				found.append("«%s» e «%s»" % [one.text, other.text])
		for node: Node in root.find_children("*", "Button", true, false):
			if not node is WorkshopWell and (node as Button).is_visible_in_tree() and ink.intersects((node as Button).get_global_rect()):
				found.append("«%s» sotto il bottone «%s»" % [one.text, (node as Button).text])
		var sheet: Node = one.get_parent()
		while sheet != null and not sheet is KraftSheet:
			sheet = sheet.get_parent()
		if sheet != null and not (sheet as Control).get_global_rect().grow(4.0).encloses(ink):
			found.append("«%s» esce dal foglio: %s in %s" % [one.text, ink, (sheet as Control).get_global_rect()])
	return found


static func _ink(text: Label) -> Rect2:
	var all := Rect2()
	for i: int in text.get_total_character_count():
		var letter: Rect2 = text.get_character_bounds(i)
		if letter.has_area():
			all = letter if not all.has_area() else all.merge(letter)
	# Le lettere non riempiono la loro riga in altezza.
	var high: float = all.size.y * 0.12 if text.get_line_count() < 2 else 5.0
	return text.get_global_transform() * all.grow_individual(-1.0, -high, -1.0, -high) if all.has_area() else all
