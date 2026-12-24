extends TestCase
## Il banco d'ascolto usato con tasti, controller e mouse veri.

const SCENE: String = "res://scenes/audio/confronto.tscn"

var screen: AudioComparison
var _path: String


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute("user://prove")
	_path = "user://prove/banco_%d.json" % Time.get_ticks_usec()
	screen = (load(SCENE) as PackedScene).instantiate()
	screen.judgements_path = _path
	add_child(screen)
	await wait_frames(3)


func after_each() -> void:
	screen.queue_free()
	await wait_frames(2)
	for path: String in [_path, _path.get_basename() + ".txt"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	InputDevice.current = InputDevice.Kind.KEYBOARD


func test_ci_sono_tutti_i_brani_e_tutti_i_suoni() -> void:
	var texts: Array = _buttons().map(func(button: Button) -> String: return button.text)
	for id: StringName in Audio.catalog.tracks:
		assert_true("audio.track." + id in texts, id)
	for id: StringName in Audio.catalog.sounds:
		assert_true("audio.sound." + id in texts, id)


func test_con_la_tastiera_si_ascolta_e_si_passa_all_originale() -> void:
	await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	assert_true(screen.is_playing)
	var first: StringName = screen.chosen
	assert_true(screen.is_track(first))
	assert_false(screen._deck.is_original)
	await _key(KEY_PAGEUP)
	assert_true(screen.is_original, "Pag su: com'era")
	assert_true(screen._deck.is_original and screen._deck.playing)
	await _key(KEY_PAGEDOWN)
	assert_false(screen.is_original, "Pag giù: com'è")
	assert_eq(screen.chosen, first)
	await _key(KEY_ESCAPE)
	assert_false(screen.is_playing, "Esc ferma")


## Passando da un lato all'altro ogni lato riprende da dov'era.
func test_i_due_lati_non_perdono_il_punto() -> void:
	screen.choose(&"grugnak")
	screen.listen()
	screen._deck.seek(20.0)
	await wait_frames(3)
	screen.set_side(true)
	await wait_frames(3)
	screen.set_side(false)
	await wait_frames(3)
	assert_true(screen._deck.get_playback_position() > 19.5, "è a %f" % screen._deck.get_playback_position())


func test_con_il_controller_si_arriva_ovunque_e_si_giudica() -> void:
	var reached: Dictionary[Control, bool] = {}
	var row: Array[JoyButton] = [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP]
	# Un giro a tappeto: da ogni comando raggiunto si prova ogni direzione.
	var open: Array[Control] = [get_viewport().gui_get_focus_owner()]
	reached[open[0]] = true
	while not open.is_empty():
		var from: Control = open.pop_back()
		for direction: JoyButton in row:
			from.grab_focus()
			await _button(direction)
			var now: Control = get_viewport().gui_get_focus_owner()
			assert_true(now != null, "il focus non si perde mai")
			if not now in reached:
				reached[now] = true
				open.append(now)
	var lost: Array = []
	for button: Button in _buttons():
		if not button in reached and not button.disabled:
			lost.append(button.text)
	assert_empty(lost, "comandi dove il controller non arriva")
	(_find("audio.verdict.redo")).grab_focus()
	await _button(JOY_BUTTON_A)
	assert_eq(screen.judgements.of(screen.chosen), AudioJudgements.Verdict.REDO)
	assert_eq(AudioJudgements.new(_path).of(screen.chosen), AudioJudgements.Verdict.REDO, "già su disco")


func test_con_il_mouse_si_sceglie_un_suono_e_si_giudica() -> void:
	await _click(_find("audio.sound.parata"))
	assert_eq(screen.chosen, &"parata")
	assert_true(screen.is_playing)
	await _click(_find("audio.verdict.better"))
	assert_eq(screen.judgements.of(&"parata"), AudioJudgements.Verdict.BETTER)
	await _click(_find("audio.side.original"))
	assert_true(screen.is_original)


func test_un_suono_che_prima_era_muto_non_ha_un_originale() -> void:
	screen.set_side(true)
	screen.choose(&"passo_erba")
	assert_false(screen.is_original)
	assert_true(_find("audio.side.original").disabled)
	await _key(KEY_PAGEUP)
	assert_false(screen.is_original)


func test_un_suono_finito_si_ferma_da_solo_e_riparte_diverso() -> void:
	screen.choose(&"fendente")
	screen.listen()
	var first: String = screen._voice.stream.resource_path
	screen.listen()
	assert_true(screen._voice.stream.resource_path != first, "un'altra variante")
	await get_tree().create_timer(0.8).timeout
	assert_false(screen.is_playing)


func test_chiudendo_la_schermata_torna_il_silenzio() -> void:
	screen.listen()
	remove_child(screen)
	assert_false(screen.is_playing)
	add_child(screen)


func test_le_scritte_ingrandite_ci_stanno() -> void:
	Settings.current.text_scale = PlayerSettings.MAX_TEXT_SCALE
	var big: AudioComparison = (load(SCENE) as PackedScene).instantiate()
	big.judgements_path = _path
	add_child(big)
	await wait_frames(4)
	var out: Array = []
	var window: Rect2 = big.get_viewport_rect()
	for node: Node in big.find_children("*", "Button", true, false):
		var button := node as Button
		var box: Rect2 = button.get_global_rect()
		if button.is_visible_in_tree() and (box.end.x > window.end.x or box.position.x < 0.0):
			out.append("%s %s" % [button.text, box])
	assert_empty(out)
	big.free()
	Settings.current.text_scale = 1.0


func _buttons() -> Array[Button]:
	var found: Array[Button] = []
	for node: Node in screen.find_children("*", "Button", true, false):
		if (node as Button).is_visible_in_tree():
			found.append(node as Button)
	return found


func _find(text: String) -> Button:
	for button: Button in _buttons():
		if button.text == text:
			return button
	fail("manca il bottone «%s»" % text)
	return null


func _click(target: Control) -> void:
	var scroll: ScrollContainer = screen.find_children("*", "ScrollContainer", true, false)[0]
	if scroll.is_ancestor_of(target):
		scroll.ensure_control_visible(target)
		await wait_frames(2)
	var at: Vector2 = target.get_viewport().get_screen_transform() * target.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = at
		event.global_position = at
		await _send(event)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		await _send(event)


func _button(index: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = pressed
		event.pressure = 1.0 if pressed else 0.0
		await _send(event)


func _send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await wait_frames(1)
