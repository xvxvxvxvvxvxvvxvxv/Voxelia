extends TestCase
## Il menu usato come farebbe una persona: tasti, pulsanti e clic veri.

const MENU: String = "res://scenes/menu/main_menu.tscn"
const FOLDER: String = "user://prove"

var hand: RealHand
var menu: MainMenu
var _settings_before: PlayerSettings
var _path_before: String


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_path_before = Settings.path
	_settings_before = PlayerSettings.load_from(_path_before)
	Settings.path = FOLDER.path_join("menu_%d.cfg" % Time.get_ticks_usec())
	Settings.restore(PlayerSettings.new())
	hand = RealHand.new()
	add_child(hand)
	menu = (load(MENU) as PackedScene).instantiate()
	add_child(menu)
	await wait_frames(3)


func after_each() -> void:
	if FileAccess.file_exists(Settings.path):
		DirAccess.remove_absolute(Settings.path)
	Settings.path = _path_before
	Settings.restore(_settings_before)
	InputDevice.current = InputDevice.Kind.KEYBOARD


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _button(text: String) -> Button:
	for node: Node in menu.root.find_children("*", "Button", true, false):
		if (node as Button).text == text and (node as Button).is_visible_in_tree():
			return node
	return null


func _row(key: StringName) -> OptionRow:
	return (menu.page as SettingsPage).rows[key]


func test_le_frecce_girano_la_corona_e_il_focus_resta_su_entra() -> void:
	assert_eq(_focus(), menu.enter_button as Control)
	await hand.key(KEY_RIGHT)
	assert_eq(menu.crown.selected, 1, "la freccia destra passa alla gemma dopo")
	await hand.key(KEY_LEFT)
	assert_eq(menu.crown.selected, 0)
	assert_eq(_focus(), menu.enter_button as Control)


func test_con_la_tastiera_si_aprono_le_impostazioni_e_si_cambiano() -> void:
	await hand.key(KEY_DOWN)
	assert_eq(_focus(), _button("Impostazioni") as Control, "giù porta alle impostazioni")
	await hand.key(KEY_ENTER)
	assert_true(menu.page is SettingsPage, "si apre la pagina")
	assert_eq(_focus(), _row(&"language") as Control, "si comincia dalla prima riga")
	await hand.key(KEY_RIGHT)
	assert_eq(Settings.current.language, "it", "la destra cambia lingua")
	await hand.key(KEY_DOWN)
	assert_eq(_focus(), _row(&"text_scale") as Control)
	await hand.key(KEY_RIGHT)
	assert_almost_eq(Settings.current.text_scale, 1.1, 0.001)
	await hand.key(KEY_ESCAPE)
	await wait_frames(2)
	assert_true(menu.page == null, "Esc chiude")
	assert_eq(_focus(), _button("Impostazioni") as Control, "il focus torna da dove si era partiti")
	assert_eq(PlayerSettings.load_from(Settings.path).language, "it", "chiudendo si salva")
	assert_eq(menu.crown.selected, 0, "la corona intanto non ha girato")


func test_con_il_controller_si_arriva_a_ogni_riga() -> void:
	await hand.pad(JOY_BUTTON_DPAD_DOWN)
	await hand.pad(JOY_BUTTON_A)
	var reached: Array[StringName] = []
	var rows: Dictionary[StringName, OptionRow] = (menu.page as SettingsPage).rows
	for i: int in rows.size():
		for key: StringName in rows:
			if rows[key] == _focus():
				reached.append(key)
		await hand.pad(JOY_BUTTON_DPAD_DOWN)
	assert_eq(reached, rows.keys() as Array[StringName], "una riga alla volta, in ordine")
	assert_eq(_focus(), menu.page.back as Control, "in fondo c'è «Indietro»")
	await hand.pad(JOY_BUTTON_A)
	await wait_frames(2)
	assert_true(menu.page == null)


func test_con_il_mouse_si_scelgono_qualita_e_cubetti() -> void:
	await hand.click(_button("Impostazioni"))
	await create_tween().tween_interval(0.4).finished
	var quality: ChoiceRow = _row(&"quality")
	await hand.click(quality.plaques[0])
	assert_eq(Settings.current.quality, PlayerSettings.Quality.LOW, "un clic su «Bassa»")
	var shake: CubeRow = _row(&"shake")
	await hand.click_at(shake.track, Vector2(CubeRow.STEP * 1.5, shake.track.size.y * 0.5))
	assert_almost_eq(Settings.current.shake, 0.4, 0.001, "un clic sul secondo cubetto")
	await hand.click_at(shake.track, Vector2(CubeRow.STEP * 0.5, shake.track.size.y * 0.5))
	await hand.click_at(shake.track, Vector2(CubeRow.STEP * 0.5, shake.track.size.y * 0.5))
	assert_almost_eq(Settings.current.shake, 0.0, 0.001, "sul primo già acceso si torna a zero")


func test_dalle_impostazioni_si_regolano_musica_e_volumi() -> void:
	await hand.click(_button("Impostazioni"))
	var music: ChoiceRow = _row(&"music_style")
	music.grab_focus()
	await hand.key(KEY_RIGHT)
	assert_eq(Settings.current.music_style, PlayerSettings.MusicStyle.ORIGINAL)
	for key: StringName in PlayerSettings.VOLUMES:
		var before: float = Settings.current.get(key)
		await hand.key(KEY_DOWN)
		assert_eq(_focus(), _row(key) as Control)
		await hand.key(KEY_LEFT)
		assert_almost_eq(Settings.current.get(key) as float, before - 0.1, 0.001, key)
	await hand.key(KEY_ESCAPE)
	await wait_frames(2)
	assert_almost_eq(PlayerSettings.load_from(Settings.path).interface_volume, 0.7, 0.001, "chiudendo si salva")


## Con le scritte al massimo la pagina si scorre, e la riga scelta si vede sempre per intero.
func test_con_le_scritte_grandi_la_riga_scelta_si_vede() -> void:
	Settings.current.text_scale = PlayerSettings.MAX_TEXT_SCALE
	await hand.click(_button("Impostazioni"))
	await wait_frames(20)
	var hidden: Array = []
	var page: SettingsPage = menu.page
	for key: StringName in page.rows:
		await wait_frames(12)
		var frame: Rect2 = page.scroll.get_global_rect().grow(2.0)
		if not frame.encloses(_focus().get_global_rect()):
			hidden.append("%s: %s in %s (scorso %s di %s, foglio alto %s)" % [key, _focus().get_global_rect(), frame, page.scroll.scroll_vertical, page.scroll.get_v_scroll_bar().max_value, page.body.size.y])
		await hand.key(KEY_DOWN)
	assert_empty(hidden)


func test_la_pagina_dei_comandi_mostra_i_tasti_del_dispositivo() -> void:
	await hand.click(_button("Comandi"))
	assert_true(menu.page is ControlsPage)
	var glyphs: Array[Node] = menu.page.find_children("*", "InputGlyph", true, false)
	var shown := func() -> int: return glyphs.filter(func(glyph: Node) -> bool: return (glyph as InputGlyph).is_visible_in_tree()).size()
	var with_keys: int = shown.call()
	assert_true(with_keys > 15, "tasti: %d" % with_keys)
	await hand.pad(JOY_BUTTON_DPAD_DOWN)
	assert_true((shown.call() as int) > 10 and shown.call() != with_keys, "con il controller cambiano: %d" % shown.call())
	await hand.pad(JOY_BUTTON_B)
	await wait_frames(2)
	assert_true(menu.page == null)


## A schermo intero non c'è la X della finestra: dal menu si deve poter uscire.
func test_dal_menu_si_esce_dal_gioco() -> void:
	var asked: Array[bool] = []
	menu.quit_wanted.connect(func() -> void: asked.append(true))
	await hand.key(KEY_DOWN)
	await hand.key(KEY_RIGHT)
	await hand.key(KEY_RIGHT)
	assert_eq(_focus(), _button("menu.quit") as Control, "la freccia arriva all'uscita")
	await hand.key(KEY_ENTER)
	assert_eq(asked.size(), 1)
