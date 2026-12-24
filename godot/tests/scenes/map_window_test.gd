extends WindowCase
## La mappa grande e quella piccola, con tasti, levette e mouse veri.

const TOWN: String = "Aldoria, la Città"

var window: MapWindow
var board: MapBoard
var map: ZoneMap


func _open(zone: String = "town", at: Vector2 = Vector2(35.5, 43.5)) -> void:
	map = SampleJourney.map_of(zone, SampleJourney.on_the_road())
	window = MapWindow.new(map, at, Vector2.DOWN, TOWN)
	await show_window(window)
	board = window.board


func test_si_apre_su_tutta_la_zona_e_dice_dove_si_e() -> void:
	await _open()
	assert_almost_eq(board.zoom, board.whole_zoom(), 0.001)
	assert_true(Rect2(Vector2.ZERO, board.size).has_point(board.spot(board.hero_at)))
	assert_eq(focus(), board as Control)
	var text: String = read(window)
	assert_true(TOWN in text and "map.news" in text and "map.reward" in text, text)
	assert_false("map.boss" in text, "in città non ci sono boss, e la legenda non ne parla")


func test_la_rotella_ingrandisce_dove_sta_il_mouse() -> void:
	await _open()
	var spot := Vector2(900.0, 300.0)
	await hand.click_at(board, spot)
	var before: Vector2 = board.tile_under(spot)
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	wheel.position = get_viewport().get_final_transform() * board.get_global_transform_with_canvas() * spot
	wheel.global_position = wheel.position
	for i: int in 4:
		await hand.send(wheel.duplicate() as InputEvent)
	assert_true(board.zoom > board.whole_zoom() * 1.8, str(board.zoom))
	assert_true(board.tile_under(spot).distance_to(before) < 0.35, "%s → %s" % [before, board.tile_under(spot)])


func test_si_trascina_con_il_mouse() -> void:
	await _open()
	board.zoom_by(3.0, board.size * 0.5)
	var from: Vector2 = board.center
	var at: Vector2 = get_viewport().get_final_transform() * board.get_global_transform_with_canvas() * Vector2(500.0, 400.0)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = at
	press.global_position = at
	await hand.send(press)
	var motion := InputEventMouseMotion.new()
	motion.position = at + Vector2(100.0, 0.0)
	motion.global_position = motion.position
	motion.relative = Vector2(100.0, 0.0)
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	await hand.send(motion)
	assert_true(board.center.x < from.x - 0.5, "la tavola segue la mano: %s → %s" % [from, board.center])
	var release := press.duplicate() as InputEventMouseButton
	release.pressed = false
	await hand.send(release)


func test_le_frecce_spostano_la_tavola_e_il_focus_non_scappa() -> void:
	await _open()
	await hand.key(KEY_ENTER)
	assert_true(board.center.distance_to(board.hero_at) < 0.01, "Invio porta dall'eroe")
	var before: Vector2 = board.center
	var press := InputEventKey.new()
	press.keycode = KEY_RIGHT
	press.physical_keycode = KEY_RIGHT
	press.pressed = true
	await hand.send(press)
	await wait_frames(12)
	var release := press.duplicate() as InputEventKey
	release.pressed = false
	await hand.send(release)
	assert_true(board.center.x > before.x, "%s → %s" % [before, board.center])
	assert_true(board.is_aiming)
	assert_eq(focus(), board as Control)


func test_si_passa_da_un_segno_all_altro_cominciando_da_chi_chiama() -> void:
	await _open()
	await hand.key(KEY_PAGEDOWN)
	assert_true(MapPins.name_of(board.pointed) == &"news", "prima chi ha una missione")
	assert_true(board.center.distance_to(board.pointed.at) < 0.01, "la tavola va lì")
	await wait_frames(20)
	assert_true(MapPins.is_calling(board.pointed), "mentre corre resta scelto")
	var first: ZoneMap.Mark = board.pointed
	await hand.pad(JOY_BUTTON_RIGHT_SHOULDER)
	assert_true(board.pointed != first, "il controller va avanti")
	await hand.pad(JOY_BUTTON_LEFT_SHOULDER)
	assert_eq(board.pointed, first, "e torna indietro")


func test_passando_sopra_un_segno_se_ne_legge_il_nome() -> void:
	await _open()
	var door: ZoneMap.Mark = map.marks.filter(func(mark: ZoneMap.Mark) -> bool: return mark.kind == ZoneMap.EXIT)[0]
	await hand.click_at(board, board.spot(door.at))
	await wait_frames(2)
	assert_eq(board.pointed, door)
	assert_true(board._tag.visible and board._tag_title.text == board.title_of(door), board._tag_title.text)


func test_i_nomi_delle_uscite_si_leggono_tutti() -> void:
	for scale: float in [1.0, PlayerSettings.MAX_TEXT_SCALE]:
		enlarge(scale)
		for zone: String in ["town", "forest", "tana@1"]:
			await _open(zone, Vector2(33.0, 15.0))
			await wait_frames(30)
			var problems: Array = []
			var pins: Array[Rect2] = []
			for mark: ZoneMap.Mark in map.marks:
				if MapPins.is_calling(mark):
					pins.append(board.pin_box(mark))
			var written: Array[ZoneMap.Mark] = board.names.keys()
			for mark: ZoneMap.Mark in map.marks:
				if mark.kind != ZoneMap.EXIT:
					continue
				if mark not in written:
					problems.append("%s senza nome" % board.title_of(mark))
					continue
				var box: Rect2 = board.names[mark]
				if not Rect2(Vector2.ZERO, board.size).encloses(box):
					problems.append("%s esce dalla tavola: %s" % [board.title_of(mark), box])
				for pin: Rect2 in pins:
					if pin.intersects(box):
						problems.append("%s sotto un segno che chiama" % board.title_of(mark))
				for other: ZoneMap.Mark in written:
					if other != mark and board.names[other].intersects(box):
						problems.append("%s e %s si coprono" % [board.title_of(mark), board.title_of(other)])
			assert_empty(problems, "%s, scritte al %d%%" % [zone, roundi(scale * 100.0)])
			stack.close_all()


func test_si_chiude_con_m_con_esc_e_col_bottone() -> void:
	for way: Callable in [func() -> void: await hand.key(KEY_M), func() -> void: await hand.key(KEY_ESCAPE), func() -> void: await hand.pad(JOY_BUTTON_BACK)]:
		await _open()
		await way.call()
		await wait_frames(2)
		assert_false(stack.is_open())


func test_ogni_segno_ha_la_sua_forma_e_il_suo_nome() -> void:
	var missing: Array = []
	var looks: Array[String] = []
	for language: String in ["it", "en"]:
		TranslationServer.set_locale(language)
		for pin: StringName in MapPins.NAMES:
			if tr(MapPins.TITLES[pin]).begins_with("map."):
				missing.append("%s senza nome in %s" % [pin, language])
	for pin: StringName in MapPins.NAMES:
		var shape: String = RegEx.create_from_string("#[0-9a-f]{6}").sub(MapPins._SHAPES[pin], "", true)
		if shape in looks:
			missing.append("%s ha la forma di un altro" % pin)
		looks.append(shape)
	assert_empty(missing)
	assert_eq(MapPins.atlas().get_width(), int(MapPins.CELL) * MapPins.NAMES.size())


func test_con_le_scritte_grandi_e_schermi_strani_il_foglio_ci_sta() -> void:
	enlarge(PlayerSettings.MAX_TEXT_SCALE)
	for language: String in ["it", "en"]:
		TranslationServer.set_locale(language)
		await _open("forest", Vector2(33.0, 15.0))
		assert_empty(spills(window), language)
		stack.close_all()


# ---------------------------------------------------------------- la mappa piccola
func _mini() -> MiniMap:
	var mini := MiniMap.new()
	root.add_child(mini)
	return mini


func test_la_mappa_piccola_gira_con_la_telecamera() -> void:
	map = SampleJourney.map_of("town", SampleJourney.on_the_road())
	var mini: MiniMap = _mini()
	var problems: Array = []
	for yaw: float in [0.0, 30.0, 90.0, 215.0]:
		var hero := Vector2(35.5, 43.5)
		mini.follow(map, hero, Vector2.DOWN, yaw)
		for stick: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2(0.6, 0.8)]:
			# Dove porta la levetta sul terreno, sulla mappa dev'essere dalla stessa parte della levetta.
			var way: Vector2 = mini.spot(hero + HeroControls.on_ground(stick, yaw)).normalized()
			if way.distance_to(stick) > 0.001:
				problems.append("%s a %s gradi diventa %s" % [stick, yaw, way])
	assert_empty(problems)


func test_senza_mappa_sparisce() -> void:
	var mini: MiniMap = _mini()
	mini.follow(null, Vector2.ZERO, Vector2.DOWN, 0.0)
	assert_false(mini.visible)
	mini.follow(SampleJourney.map_of("tana@1", SampleJourney.on_the_road()), Vector2(5.0, 5.0), Vector2.DOWN, 0.0)
	assert_true(mini.visible)


func test_la_tavola_di_una_zona_si_fa_una_volta_sola() -> void:
	map = SampleJourney.map_of("town", SampleJourney.on_the_road())
	assert_true(MapPicture.of(map) == MapPicture.of(map))
