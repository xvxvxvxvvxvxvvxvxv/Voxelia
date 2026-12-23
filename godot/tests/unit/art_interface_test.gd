extends TestCase
## Le tre interfacce della tappa 2: aspetto diverso, stesso comportamento.

const MATERIALS: PackedStringArray = ["Bottega", "Vetrata", "Arazzo"]

var stage: ArtStage
var _locale: String


func before_each() -> void:
	_locale = TranslationServer.get_locale()
	stage = ArtStage.new(ArtStage.DUNGEON)
	add_child(stage)


func after_each() -> void:
	TranslationServer.set_locale(_locale)
	InputDevice.current = InputDevice.Kind.KEYBOARD


func _all() -> Array[ArtInterface]:
	var directions: Array[ArtDirection] = [WorkshopDirection.new(), GlassDirection.new(), TapestryDirection.new()]
	var made: Array[ArtInterface] = []
	for direction: ArtDirection in directions:
		var interface: ArtInterface = direction.interface(HeroSheet.sample(), stage)
		add_child(interface)
		made.append(interface)
	return made


func test_ogni_direzione_ha_la_sua_interfaccia() -> void:
	var kinds: Array = _all().map(func(it: ArtInterface) -> String: return (it.get_script() as Script).get_global_name())
	assert_eq(kinds, ["WorkshopInterface", "GlassInterface", "TapestryInterface"])


func test_lo_zaino_si_apre_sull_oggetto_piu_utile_e_si_richiude() -> void:
	var all: Array[ArtInterface] = _all()
	for i: int in all.size():
		assert_false(all[i].bag_open, MATERIALS[i])
		all[i].toggle_bag()
		assert_true(all[i].bag_open, MATERIALS[i])
		assert_eq(all[i].selected.name, "Mannaia di Grugnak", MATERIALS[i])
	await wait_frames(3)
	for i: int in all.size():
		all[i].toggle_bag()
		assert_false(all[i].bag_open, MATERIALS[i])


func test_il_filtro_mostra_solo_quel_tipo_e_sposta_la_scelta() -> void:
	for interface: ArtInterface in _all():
		interface.toggle_bag()
		interface.set_filter(&"h")
		assert_true(interface.shown_items().size() > 0)
		assert_true(interface.shown_items().all(func(item: GearItem) -> bool: return item.slot == &"h"))
		assert_eq(interface.selected.slot, &"h")


func test_indossare_cambia_i_numeri_e_il_confronto() -> void:
	for interface: ArtInterface in _all():
		interface.toggle_bag()
		assert_eq(interface.comparison(interface.selected), [["Attacco", 100, 2, ""], ["Critico", 6, -1, "%"]] as Array[Array])
		interface.wear_selected()
		assert_true(interface.is_worn(interface.selected))
		assert_eq(interface.hero.attack(), 132)
		assert_eq(interface.comparison(interface.selected)[0], ["Attacco", 100, 0, ""])


## Le scritte dei bottoni devono starci, in tutte e due le lingue.
func test_i_bottoni_contengono_il_loro_testo() -> void:
	var problems: Array = []
	for locale: String in ["it", "en"]:
		TranslationServer.set_locale(locale)
		for interface: ArtInterface in _all():
			interface.toggle_bag()
			await wait_frames(2)
			for order: int in ArtInterface.ORDERS.size():
				interface.next_order()
				for node: Node in interface.root.find_children("*", "Button", true, false):
					var button := node as Button
					var wide: float = button.get_theme_font(&"font").get_string_size(button.atr(button.text), HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size(&"font_size")).x
					var room: float = button.size.x if not button is WovenPatch else (button as WovenPatch).box.size.x * Stitch.SIDE
					if wide > room - 16.0:
						problems.append("%s, %s: «%s» è largo %d su %d" % [(interface.get_script() as Script).get_global_name(), locale, button.atr(button.text), wide, room])
			interface.free()
	assert_empty(problems)


## Con le sole frecce (o la croce del controller) si arriva a tutto quello che si può premere.
func test_con_le_frecce_si_arriva_ovunque() -> void:
	var problems: Array = []
	for interface: ArtInterface in _all():
		interface.toggle_bag()
		await create_tween().tween_interval(0.7).finished
		var start: Control = get_viewport().gui_get_focus_owner()
		if start == null:
			problems.append("%s: niente focus all'apertura" % interface)
			continue
		var reached: Dictionary[Control, bool] = {start: true}
		var waiting: Array[Control] = [start]
		while not waiting.is_empty():
			var here: Control = waiting.pop_back()
			for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
				var next: Control = here.find_valid_focus_neighbor(side)
				if next != null and not reached.has(next):
					reached[next] = true
					waiting.append(next)
		for node: Node in interface.root.find_children("*", "Button", true, false):
			var button := node as Button
			if button.is_visible_in_tree() and button.focus_mode == Control.FOCUS_ALL and not reached.has(button):
				problems.append("%s: non si arriva a «%s» %s" % [(interface.get_script() as Script).get_global_name(), button.text if button.text else button.tooltip_text, button.global_position])
		interface.free()
	assert_empty(problems)


func test_un_oggetto_sta_nel_suo_quadrato_e_al_centro() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.0, 4.0, 0.5)
	var box: AABB = ItemStudio.fitted(mesh, Basis(Vector3.BACK, 0.6), 0.92) * mesh.get_aabb()
	assert_almost_eq(maxf(box.size.x, box.size.y), 0.92, 0.001)
	assert_almost_eq(box.get_center().length(), 0.0, 0.001)
	var small: AABB = ItemStudio.fitted(mesh, Basis.IDENTITY, 100.0, 1.0) * mesh.get_aabb()
	assert_almost_eq(small.size.y, 4.0, 0.001, "un oggetto piccolo non si gonfia oltre misura")


## Due scritte non si coprono mai, in nessuna delle due lingue.
func test_le_scritte_non_si_sovrappongono() -> void:
	var problems: Array = []
	for locale: String in ["it", "en"]:
		TranslationServer.set_locale(locale)
		for interface: ArtInterface in _all():
			interface.toggle_bag()
			await wait_frames(3)
			var written: Dictionary[Label, PackedVector2Array] = {}
			for node: Node in interface.root.find_children("*", "Label", true, false):
				var text := node as Label
				if text.is_visible_in_tree() and not text.text.is_empty():
					written[text] = _ink(text)
			for one: Label in written:
				for other: Label in written:
					if one.get_instance_id() < other.get_instance_id() and not Geometry2D.intersect_polygons(written[one], written[other]).is_empty():
						problems.append("%s, %s: «%s» e «%s»" % [(interface.get_script() as Script).get_global_name(), locale, one.atr(one.text), other.atr(other.text)])
			interface.free()
	assert_empty(problems)


## Dove stanno le lettere sullo schermo: quattro angoli, perché un cartellino può essere storto.
static func _ink(text: Label) -> PackedVector2Array:
	var all := Rect2()
	for i: int in text.get_total_character_count():
		var letter: Rect2 = text.get_character_bounds(i)
		if letter.has_area():
			all = letter if not all.has_area() else all.merge(letter)
	all = all.grow(-3.0)
	return text.get_global_transform() * PackedVector2Array([all.position, Vector2(all.end.x, all.position.y), all.end, Vector2(all.position.x, all.end.y)])


## La finestra non è sempre 16:9: con la barra del titolo, su un monitor largo o su un portatile 16:10 i pezzi restano
## attaccati ai loro bordi, alla stessa distanza, e i fondi arrivano fino in fondo.
func test_con_ogni_proporzione_i_margini_sono_gli_stessi() -> void:
	var problems: Array = []
	var directions: Array[ArtDirection] = [WorkshopDirection.new(), GlassDirection.new(), TapestryDirection.new()]
	for i: int in directions.size():
		for open: bool in [false, true]:
			var wanted := Rect2()
			for size: Vector2i in [Vector2i(1920, 1080), Vector2i(1962, 1080), Vector2i(2560, 1080), Vector2i(1920, 1200), Vector2i(1920, 1440)]:
				var window := SubViewport.new()
				window.size = size
				add_child(window)
				var interface: ArtInterface = directions[i].interface(HeroSheet.sample(), stage)
				interface.bag_open = open
				window.add_child(interface)
				await wait_frames(2)
				var margins: Rect2 = _margins(interface.root, Vector2(size))
				if size == Vector2i(1920, 1080):
					wanted = margins
				for side: Array in [["sinistra", margins.position.x, wanted.position.x], ["alto", margins.position.y, wanted.position.y], ["destra", margins.size.x, wanted.size.x], ["basso", margins.size.y, wanted.size.y]]:
					# A zaino chiuso la Bottega non ha niente a destra.
					if side[0] == "destra" and not open and i == 0:
						continue
					if (side[1] as float) > 30.0 or absf((side[1] as float) - (side[2] as float)) > 3.0:
						problems.append("%s %s, zaino %s: a %s %d, in 16:9 %d" % [MATERIALS[i], size, "aperto" if open else "chiuso", side[0], side[1], side[2]])
				window.free()
	assert_empty(problems)


## La finestra si può anche allargare mentre lo zaino è aperto, e poi tornare com'era.
func test_se_la_finestra_cambia_misura_i_pezzi_la_seguono() -> void:
	var problems: Array = []
	var directions: Array[ArtDirection] = [WorkshopDirection.new(), GlassDirection.new(), TapestryDirection.new()]
	for i: int in directions.size():
		var window := SubViewport.new()
		window.size = Vector2i(1920, 1080)
		add_child(window)
		var interface: ArtInterface = directions[i].interface(HeroSheet.sample(), stage)
		interface.bag_open = true
		window.add_child(interface)
		await wait_frames(2)
		var wanted: Rect2 = _margins(interface.root, Vector2(window.size))
		for size: Vector2i in [Vector2i(2560, 1080), Vector2i(1920, 1300), Vector2i(1920, 1080)]:
			window.size = size
			await wait_frames(2)
			var margins: Rect2 = _margins(interface.root, Vector2(size))
			if maxf((margins.position - wanted.position).abs().length(), (margins.size - wanted.size).abs().length()) > 4.0:
				problems.append("%s portata a %s: margini %s invece di %s" % [MATERIALS[i], size, margins, wanted])
			for node: Node in interface.root.find_children("*", "Button", true, false):
				var button := node as Button
				if button.is_visible_in_tree() and not Rect2(Vector2.ZERO, size).encloses(button.get_global_rect()):
					problems.append("%s portata a %s: «%s» esce dalla finestra, %s" % [MATERIALS[i], size, button.text if button.text else button.tooltip_text, button.get_global_rect()])
		window.free()
	assert_empty(problems)


## Quanto spazio resta fra i pezzi che si vedono e i quattro bordi: sinistra e alto in «position», destra e basso in «size».
static func _margins(root: Control, window: Vector2) -> Rect2:
	var all := Rect2()
	for node: Node in root.find_children("*", "Control", true, false):
		var piece := node as Control
		var drawn: bool = piece is Label or piece is TextureRect or piece is ColorRect or piece is Button
		if drawn and piece.is_visible_in_tree() and piece.size.x > 0.0:
			var box: Rect2 = piece.get_global_transform() * Rect2(Vector2.ZERO, piece.size)
			# Un velo grande come la finestra non dice niente su dove stanno i pezzi.
			if not box.encloses(Rect2(Vector2.ZERO, window)):
				all = box if not all.has_area() else all.merge(box)
	return Rect2(all.position, window - all.end)
